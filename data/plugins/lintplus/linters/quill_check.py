#!/usr/bin/env python3
"""Lightweight fallback syntax checkers used by Quill's lint+ linters."""

import json
import re
import sys


def report(path, line, column, message):
    print("%s:%d:%d: %s" % (path, max(1, line), max(1, column), message))


def check_json(path, text):
    try:
        json.loads(text)
    except json.JSONDecodeError as exc:
        report(path, exc.lineno, exc.colno, exc.msg)


def check_yaml(path, text):
    try:
        import yaml
    except ImportError:
        return
    try:
        list(yaml.safe_load_all(text))
    except yaml.YAMLError as exc:
        mark = getattr(exc, "problem_mark", None)
        line = mark.line + 1 if mark is not None else 1
        column = mark.column + 1 if mark is not None else 1
        message = getattr(exc, "problem", None) or str(exc).splitlines()[0]
        report(path, line, column, message)


def check_lua(path, text):
    stack = []
    brackets = {")": "(", "]": "[", "}": "{"}
    openers = {"function", "if", "do", "repeat"}
    n = len(text)
    i = 0
    line = 1
    column = 1

    def advance(start, stop):
        nonlocal line, column
        segment = text[start:stop]
        newlines = segment.count("\n")
        if newlines:
            line += newlines
            column = len(segment) - segment.rfind("\n")
        else:
            column += stop - start
        return stop

    while i < n:
        ch = text[i]
        if ch == "\n":
            line += 1
            column = 1
            i += 1
            continue
        if text.startswith("--", i):
            start_line, start_col = line, column
            match = re.match(r"\[(=*)\[", text[i + 2:])
            if match:
                close = "]" + match.group(1) + "]"
                end = text.find(close, i + 2 + len(match.group(0)))
                if end == -1:
                    report(path, start_line, start_col, "unfinished long comment")
                    return
                i = advance(i, end + len(close))
                continue
            end = text.find("\n", i)
            if end == -1:
                break
            i = advance(i, end)
            continue
        if ch == "[":
            match = re.match(r"\[(=*)\[", text[i:])
            if match:
                start_line, start_col = line, column
                close = "]" + match.group(1) + "]"
                end = text.find(close, i + len(match.group(0)))
                if end == -1:
                    report(path, start_line, start_col, "unfinished long string")
                    return
                i = advance(i, end + len(close))
                continue
        if ch in "\"'":
            quote = ch
            start_i, start_line, start_col = i, line, column
            j = i + 1
            closed = False
            while j < n:
                if text[j] == "\\":
                    j += 2
                    continue
                if text[j] == quote:
                    j += 1
                    closed = True
                    break
                if text[j] == "\n":
                    break
                j += 1
            if not closed:
                report(path, start_line, start_col, "unfinished string")
                i = advance(i, min(j, n))
                continue
            i = advance(i, j)
            continue
        if ch.isalpha() or ch == "_":
            match = re.match(r"[A-Za-z_][A-Za-z0-9_]*", text[i:])
            word = match.group(0)
            if word in openers:
                stack.append((word, line, column))
            elif word == "end":
                if not stack or stack[-1][0] == "repeat":
                    report(path, line, column, "unexpected 'end'")
                else:
                    stack.pop()
            elif word == "until":
                if not stack or stack[-1][0] != "repeat":
                    report(path, line, column, "unexpected 'until'")
                else:
                    stack.pop()
            i = advance(i, i + len(word))
            continue
        if ch.isdigit():
            match = re.match(r"[0-9][0-9A-Za-z_.]*", text[i:])
            i = advance(i, i + len(match.group(0)))
            continue
        if ch in "([{":
            stack.append((ch, line, column))
            advance(i, i + 1)
            i += 1
            continue
        if ch in ")]}":
            want = brackets[ch]
            if not stack or stack[-1][0] != want:
                report(path, line, column, "unexpected '%s'" % ch)
            else:
                stack.pop()
            advance(i, i + 1)
            i += 1
            continue
        advance(i, i + 1)
        i += 1

    for kind, open_line, open_col in stack:
        if kind in ("(", "[", "{"):
            report(path, open_line, open_col, "unclosed '%s'" % kind)
        elif kind == "repeat":
            report(path, open_line, open_col, "'repeat' without 'until'")
        else:
            report(path, open_line, open_col, "'%s' without 'end'" % kind)


def check_c_like(path, text, rust=False):
    stack = []
    brackets = {")": "(", "]": "[", "}": "{"}
    n = len(text)
    i = 0
    line = 1
    column = 1

    def advance(start, stop):
        nonlocal line, column
        segment = text[start:stop]
        newlines = segment.count("\n")
        if newlines:
            line += newlines
            column = len(segment) - segment.rfind("\n")
        else:
            column += stop - start
        return stop

    def scan_string(start, quote, multiline=False):
        j = start + 1
        while j < n:
            if text[j] == "\\":
                j += 2
                continue
            if text[j] == quote:
                return j + 1, True
            if text[j] == "\n" and not multiline:
                return j, False
            j += 1
        return n, False

    while i < n:
        ch = text[i]
        if ch == "\n":
            line += 1
            column = 1
            i += 1
            continue
        if text.startswith("//", i):
            end = text.find("\n", i)
            if end == -1:
                break
            i = advance(i, end)
            continue
        if text.startswith("/*", i):
            start_line, start_col = line, column
            if rust:
                depth, j = 1, i + 2
                while j < n and depth:
                    if text.startswith("/*", j):
                        depth += 1
                        j += 2
                    elif text.startswith("*/", j):
                        depth -= 1
                        j += 2
                    else:
                        j += 1
                if depth:
                    report(path, start_line, start_col, "unfinished block comment")
                    return
                i = advance(i, j)
                continue
            end = text.find("*/", i + 2)
            if end == -1:
                report(path, start_line, start_col, "unfinished block comment")
                return
            i = advance(i, end + 2)
            continue
        if rust and (ch == "r" or ch == "b") and i + 1 < n:
            match = re.match(r"(?:b?r)(#*)\"", text[i:])
            if match:
                hashes = match.group(1)
                close = "\"" + hashes
                end = text.find(close, i + len(match.group(0)))
                if end == -1:
                    report(path, line, column, "unfinished raw string")
                    return
                i = advance(i, end + len(close))
                continue
        if ch in "\"'":
            start_line, start_col = line, column
            if rust and ch == "'":
                match = re.match(r"'(?:\\(?:.|x[0-9a-fA-F]{2}|u\{[0-9a-fA-F_]+\})|[^'\\])'", text[i:])
                if not match:
                    advance(i, i + 1)
                    i += 1
                    continue
                i = advance(i, i + len(match.group(0)))
                continue
            end, closed = scan_string(i, ch, multiline=(ch == "`") or rust)
            if not closed:
                report(path, start_line, start_col, "unfinished string")
                i = advance(i, min(end, n))
                continue
            i = advance(i, end)
            continue
        if ch == "`" and not rust:
            start_line, start_col = line, column
            end, closed = scan_string(i, "`", multiline=True)
            if not closed:
                report(path, start_line, start_col, "unfinished template string")
                i = advance(i, end)
                continue
            i = advance(i, end)
            continue
        if ch == "/" and not rust:
            prev = text[:i].rstrip()
            pch = prev[-1] if prev else ""
            pword = re.search(r"([A-Za-z_$][A-Za-z0-9_$]*)$", prev)
            pword = pword.group(1) if pword else ""
            if pch in "([{:;,=!&|?+-*%^~<>" or pword in (
                "return", "case", "throw", "typeof", "void", "delete", "in",
                "of", "new", "yield", "await", "else", "do",
            ):
                j = i + 1
                in_class = False
                closed = False
                while j < n and text[j] != "\n":
                    if text[j] == "\\":
                        j += 2
                        continue
                    if text[j] == "[":
                        in_class = True
                    elif text[j] == "]":
                        in_class = False
                    elif text[j] == "/" and not in_class:
                        j += 1
                        closed = True
                        break
                    j += 1
                if closed:
                    i = advance(i, j)
                    continue
        if ch in "([{":
            stack.append((ch, line, column))
            advance(i, i + 1)
            i += 1
            continue
        if ch in ")]}":
            want = brackets[ch]
            if not stack or stack[-1][0] != want:
                report(path, line, column, "unexpected '%s'" % ch)
            else:
                stack.pop()
            advance(i, i + 1)
            i += 1
            continue
        advance(i, i + 1)
        i += 1

    for kind, open_line, open_col in stack:
        report(path, open_line, open_col, "unclosed '%s'" % kind)


def check_css(path, text):
    check_c_like(path, text)


def check_html(path, text):
    from html.parser import HTMLParser

    void = {
        "area", "base", "br", "col", "embed", "hr", "img", "input", "link",
        "meta", "param", "source", "track", "wbr",
    }
    optional_close = {"p", "li", "dt", "dd", "tr", "td", "th", "option", "thead", "tbody", "tfoot"}
    errors = []
    stack = []

    class Checker(HTMLParser):
        def handle_starttag(self, tag, attrs):
            if tag in void:
                return
            if tag in optional_close and stack and stack[-1][0] == tag:
                stack.pop()
            stack.append((tag, self.getpos()[0], self.getpos()[1] + 1))

        def handle_startendtag(self, tag, attrs):
            return

        def handle_endtag(self, tag):
            if tag in void:
                return
            line, col = self.getpos()[0], self.getpos()[1] + 1
            if not stack:
                errors.append((line, col, "unexpected closing tag </%s>" % tag))
                return
            if stack[-1][0] == tag:
                stack.pop()
                return
            index = None
            for idx in range(len(stack) - 1, -1, -1):
                if stack[idx][0] == tag:
                    index = idx
                    break
            if index is None:
                errors.append((line, col, "unexpected closing tag </%s>" % tag))
                return
            expected = stack[-1][0]
            errors.append((line, col, "mismatched closing tag </%s>, expected </%s>" % (tag, expected)))
            del stack[index:]

    parser = Checker(convert_charrefs=False)
    try:
        parser.feed(text)
        parser.close()
    except Exception as exc:
        errors.append((parser.getpos()[0], parser.getpos()[1] + 1, str(exc)))
    for tag, line, col in stack:
        if tag not in optional_close:
            errors.append((line, col, "unclosed tag <%s>" % tag))
    for line, col, message in errors:
        report(path, line, col, message)


def check_xml(path, text):
    from xml.parsers import expat

    parser = expat.ParserCreate()
    try:
        parser.Parse(text, True)
    except expat.ExpatError as exc:
        report(path, exc.lineno, exc.offset + 1, expat.ErrorString(exc.code))


def check_env(path, text):
    pattern = re.compile(r"^\s*(?:export\s+)?[A-Za-z_][A-Za-z0-9_]*\s*=")
    for lineno, line in enumerate(text.splitlines(), 1):
        stripped = line.strip()
        if not stripped or stripped.startswith("#"):
            continue
        if not pattern.match(line):
            report(path, lineno, 1, "expected KEY=VALUE")


def check_sql(path, text):
    import sqlite3

    connection = sqlite3.connect(":memory:")

    def check_statement(statement, start_line):
        try:
            connection.execute("EXPLAIN " + statement)
        except sqlite3.Error as exc:
            message = str(exc)
            lowered = message.lower()
            if (
                "syntax error" not in lowered
                and "incomplete input" not in lowered
                and "unrecognized token" not in lowered
            ):
                return
            line = start_line
            match = re.search(r'near "([^"]+)"', message)
            if match:
                token = match.group(1)
                for offset, text_line in enumerate(statement.splitlines()):
                    if re.search(
                        r"(?<![A-Za-z0-9_])" + re.escape(token) + r"(?![A-Za-z0-9_])",
                        text_line,
                        re.IGNORECASE,
                    ):
                        line = start_line + offset
                        break
            elif "incomplete input" in lowered:
                line = start_line + statement.count("\n")
            report(path, line, 1, message)

    buffer = []
    start_line = 1
    for lineno, line in enumerate(text.splitlines(), 1):
        if not buffer:
            start_line = lineno
        buffer.append(line)
        statement = "\n".join(buffer)
        if sqlite3.complete_statement(statement):
            check_statement(statement, start_line)
            buffer = []
    if buffer and "\n".join(buffer).strip():
        check_statement("\n".join(buffer), start_line)


def check_dockerfile(path, text):
    valid = {
        "FROM", "RUN", "CMD", "LABEL", "MAINTAINER", "EXPOSE", "ENV", "ADD",
        "COPY", "ENTRYPOINT", "VOLUME", "USER", "WORKDIR", "ARG", "ONBUILD",
        "STOPSIGNAL", "HEALTHCHECK", "SHELL",
    }
    lines = text.splitlines()
    i = 0
    saw_from = False
    while i < len(lines):
        raw = lines[i].strip()
        if not raw or raw.startswith("#"):
            i += 1
            continue
        start = i + 1
        parts = []
        current = raw
        while current.endswith("\\"):
            parts.append(current[:-1].rstrip())
            i += 1
            if i >= len(lines):
                report(path, start, 1, "line continuation at end of file")
                current = ""
                break
            current = lines[i].strip()
        if current:
            parts.append(current)
        if not parts:
            i += 1
            continue
        logical = " ".join(parts).strip()
        match = re.match(r"^([A-Za-z]+)(?:\s+(.*))?$", logical)
        if not match:
            report(path, start, 1, "invalid instruction")
            i += 1
            continue
        instruction = match.group(1).upper()
        rest = (match.group(2) or "").strip()
        if instruction not in valid:
            report(path, start, 1, "unknown instruction %s" % instruction)
        elif instruction == "FROM":
            if not saw_from:
                saw_from = True
            if not rest:
                report(path, start, 1, "FROM requires an argument")
        elif not saw_from and instruction != "ARG":
            report(path, start, 1, "the first instruction must be FROM")
        i += 1
    if not saw_from:
        report(path, 1, 1, "missing FROM instruction")


def check_markdown(path, text):
    fence = None
    for lineno, line in enumerate(text.splitlines(), 1):
        stripped = line.lstrip()
        match = re.match(r"^(`{3,}|~{3,})", stripped)
        if not match:
            continue
        marker = match.group(1)
        if fence is None:
            fence = (marker[0], len(marker), lineno, 1)
        elif marker[0] == fence[0] and len(marker) >= fence[1]:
            fence = None
    if fence is not None:
        report(path, fence[2], fence[3], "unclosed code fence")


def main():
    if len(sys.argv) < 3:
        return 1
    mode, path = sys.argv[1], sys.argv[2]
    try:
        with open(path, "r", encoding="utf-8", errors="replace") as handle:
            text = handle.read()
    except OSError as exc:
        report(path, 1, 1, str(exc))
        return 0
    checks = {
        "json": check_json,
        "yaml": check_yaml,
        "lua": check_lua,
        "css": check_css,
        "html": check_html,
        "xml": check_xml,
        "env": check_env,
        "sql": check_sql,
        "dockerfile": check_dockerfile,
        "markdown": check_markdown,
        "jslike": lambda p, t: check_c_like(p, t, rust=False),
        "go": lambda p, t: check_c_like(p, t, rust=False),
        "rust": lambda p, t: check_c_like(p, t, rust=True),
    }
    callback = checks.get(mode)
    if callback is not None:
        callback(path, text)
    return 0


if __name__ == "__main__":
    sys.exit(main())
