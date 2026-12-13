#!/usr/bin/env python3
"""Comment- and format-preserving edits for JSON / JSONC config files (used by install.sh).

    jsonc_merge.py parse FILE
        Print FILE's value as plain JSON (comments and trailing commas allowed).
    jsonc_merge.py apply FILE NEW_JSON OUT
        Write FILE's text to OUT, edited so its value equals the JSON in NEW_JSON.
        Only added keys, appended array items, and replaced values are written as
        text edits; everything else (comments, indentation, key order) is kept.

Exits 1 without output if FILE isn't valid JSONC, if the change would remove a
key, or if the edited text doesn't parse back to exactly NEW_JSON.
"""
import json
import sys


class JsoncError(Exception):
    pass


class Node:
    __slots__ = ("kind", "start", "end", "value", "members", "items", "close")


class Parser:
    def __init__(self, text):
        self.t = text
        self.i = 0

    def skip(self):
        t = self.t
        while self.i < len(t):
            c = t[self.i]
            if c in " \t\r\n":
                self.i += 1
            elif t.startswith("//", self.i):
                j = t.find("\n", self.i)
                self.i = len(t) if j < 0 else j
            elif t.startswith("/*", self.i):
                j = t.find("*/", self.i + 2)
                if j < 0:
                    raise JsoncError("unterminated comment")
                self.i = j + 2
            else:
                break

    def peek(self):
        return self.t[self.i : self.i + 1]

    def parse_value(self):
        self.skip()
        c = self.peek()
        if c == "{":
            return self.parse_object()
        if c == "[":
            return self.parse_array()
        node = Node()
        node.kind = "scalar"
        node.start = self.i
        if c == '"':
            node.value = self.parse_string()
        else:
            j = self.i
            while j < len(self.t) and self.t[j] not in ",}] \t\r\n/":
                j += 1
            token = self.t[self.i : j]
            try:
                node.value = json.loads(token)
            except ValueError:
                raise JsoncError("unexpected token %r" % token)
            self.i = j
        node.end = self.i
        return node

    def parse_string(self):
        t = self.t
        j = self.i + 1
        while j < len(t):
            if t[j] == "\\":
                j += 2
                continue
            if t[j] == '"':
                break
            if t[j] == "\n":
                raise JsoncError("newline in string")
            j += 1
        else:
            raise JsoncError("unterminated string")
        value = json.loads(t[self.i : j + 1])
        self.i = j + 1
        return value

    def parse_object(self):
        node = Node()
        node.kind = "object"
        node.start = self.i
        node.members = []  # (key, key_start, value_node, comma_pos or None)
        self.i += 1
        while True:
            self.skip()
            if self.peek() == "}":
                break
            if self.peek() != '"':
                raise JsoncError("expected a key at offset %d" % self.i)
            key_start = self.i
            key = self.parse_string()
            self.skip()
            if self.peek() != ":":
                raise JsoncError("expected ':' at offset %d" % self.i)
            self.i += 1
            value = self.parse_value()
            self.skip()
            comma = None
            if self.peek() == ",":
                comma = self.i
                self.i += 1
            elif self.peek() != "}":
                raise JsoncError("expected ',' or '}' at offset %d" % self.i)
            node.members.append((key, key_start, value, comma))
        node.close = self.i
        self.i += 1
        node.end = self.i
        node.value = {}
        for key, _, value, _ in node.members:
            node.value[key] = value.value
        return node

    def parse_array(self):
        node = Node()
        node.kind = "array"
        node.start = self.i
        node.items = []  # (value_node, comma_pos or None)
        self.i += 1
        while True:
            self.skip()
            if self.peek() == "]":
                break
            value = self.parse_value()
            self.skip()
            comma = None
            if self.peek() == ",":
                comma = self.i
                self.i += 1
            elif self.peek() != "]":
                raise JsoncError("expected ',' or ']' at offset %d" % self.i)
            node.items.append((value, comma))
        node.close = self.i
        self.i += 1
        node.end = self.i
        node.value = [item.value for item, _ in node.items]
        return node


def parse(text):
    parser = Parser(text)
    root = parser.parse_value()
    parser.skip()
    if parser.i != len(text):
        raise JsoncError("trailing content at offset %d" % parser.i)
    return root


def same(a, b):
    """Deep equality that also distinguishes true from 1 and keeps types strict."""
    return json.dumps(a, sort_keys=True) == json.dumps(b, sort_keys=True)


class Editor:
    def __init__(self, text):
        self.t = text
        self.edits = []  # (start, end, replacement)
        self.unit = self.detect_indent_unit()

    def detect_indent_unit(self):
        for line in self.t.splitlines():
            stripped = line.lstrip(" \t")
            if stripped and stripped != line:
                return line[: len(line) - len(stripped)]
        return "  "

    def line_indent(self, pos):
        line_start = self.t.rfind("\n", 0, pos) + 1
        j = line_start
        while j < len(self.t) and self.t[j] in " \t":
            j += 1
        return self.t[line_start:j]

    def multiline(self, node, first_child_pos):
        return "\n" in self.t[node.start : first_child_pos]

    def render(self, value, indent, inline):
        if inline:
            return json.dumps(value, ensure_ascii=False)
        return json.dumps(value, indent=self.unit, ensure_ascii=False).replace("\n", "\n" + indent)

    def entry(self, key, value, indent, inline):
        return json.dumps(key, ensure_ascii=False) + ": " + self.render(value, indent, inline)

    def insert_entries(self, node, entries, at_start):
        """entries: rendered-later list of (key, value) for objects, or values for arrays."""
        is_object = node.kind == "object"
        children = node.members if is_object else node.items
        def child_start(c):
            return c[1] if is_object else c[0].start
        def text(e, indent, inline):
            return self.entry(e[0], e[1], indent, inline) if is_object else self.render(e, indent, inline)

        if not children:
            indent = self.line_indent(node.start) + self.unit
            body = ",".join("\n" + indent + text(e, indent, False) for e in entries)
            self.edits.append((node.start + 1, node.start + 1, body + "\n" + self.line_indent(node.start)))
            return

        inline = not self.multiline(node, child_start(children[0]))
        indent = self.line_indent(child_start(children[0]))
        if at_start:
            if inline:
                body = "".join(text(e, indent, True) + ", " for e in entries)
                self.edits.append((child_start(children[0]), child_start(children[0]), body))
            else:
                body = "".join("\n" + indent + text(e, indent, False) + "," for e in entries)
                self.edits.append((node.start + 1, node.start + 1, body))
            return

        last = children[-1]
        last_value = last[2] if is_object else last[0]
        comma = last[3] if is_object else last[1]
        anchor = last_value.end if comma is None else comma + 1
        if inline:
            if comma is None:
                body = "".join(", " + text(e, indent, True) for e in entries)
            else:
                body = "".join(" " + text(e, indent, True) + "," for e in entries)
            self.edits.append((anchor, anchor, body))
            return

        # Keep a comment that ends the last entry's line attached to that entry
        eol = self.comment_tail_end(anchor)
        if comma is None:
            body = ",".join("\n" + indent + text(e, indent, False) for e in entries)
            if eol == anchor:
                self.edits.append((anchor, anchor, "," + body))
            else:
                self.edits.append((anchor, anchor, ","))
                self.edits.append((eol, eol, body))
        else:  # keep the existing trailing-comma style
            body = "".join("\n" + indent + text(e, indent, False) + "," for e in entries)
            self.edits.append((eol, eol, body))

    def comment_tail_end(self, pos):
        """End of the line at pos if only whitespace and comments follow on it, else pos."""
        t = self.t
        j = pos
        while j < len(t) and t[j] in " \t":
            j += 1
        if t.startswith("//", j):
            k = t.find("\n", j)
            return len(t) if k < 0 else k
        if t.startswith("/*", j):
            k = t.find("*/", j + 2)
            if k >= 0 and "\n" not in t[j:k]:
                rest = k + 2
                while rest < len(t) and t[rest] in " \t":
                    rest += 1
                if rest >= len(t) or t[rest] in "\r\n":
                    return rest
        return pos

    def replace(self, node, new):
        inline = "\n" not in self.t[node.start : node.end] and not isinstance(new, (dict, list))
        indent = self.line_indent(node.start)
        self.edits.append((node.start, node.end, self.render(new, indent, inline)))

    def diff(self, node, new):
        if node.kind == "object" and isinstance(new, dict):
            old = node.value
            removed = [k for k in old if k not in new]
            if removed:
                raise JsoncError("refusing to remove keys: %s" % ", ".join(removed))
            latest = {}
            for member in node.members:
                latest[member[0]] = member
            for key in old:
                if not same(old[key], new[key]):
                    self.diff(latest[key][2], new[key])
            keys = list(new)
            first_existing = next((n for n, k in enumerate(keys) if k in old), len(keys))
            head = [(k, new[k]) for k in keys[:first_existing] if k not in old]
            tail = [(k, new[k]) for k in keys[first_existing:] if k not in old]
            if head and node.members:
                self.insert_entries(node, head, at_start=True)
            if tail or (head and not node.members):
                self.insert_entries(node, (head if not node.members else []) + tail, at_start=False)
        elif node.kind == "array" and isinstance(new, list) and len(new) > len(node.value) \
                and same(new[: len(node.value)], node.value):
            self.insert_entries(node, new[len(node.value):], at_start=False)
        elif not same(node.value, new):
            self.replace(node, new)

    def result(self):
        text = self.t
        for start, end, replacement in sorted(self.edits, key=lambda e: (e[0], e[1]), reverse=True):
            text = text[:start] + replacement + text[end:]
        return text


def read(path):
    with open(path, encoding="utf-8") as f:
        text = f.read()
    bom = text.startswith("﻿")
    return (text[1:] if bom else text), bom


def main(argv):
    if len(argv) == 3 and argv[1] == "parse":
        text, _ = read(argv[2])
        sys.stdout.write(json.dumps(parse(text).value, ensure_ascii=False))
        return 0
    if len(argv) == 5 and argv[1] == "apply":
        text, bom = read(argv[2])
        with open(argv[3], encoding="utf-8") as f:
            new = json.load(f)
        root = parse(text)
        editor = Editor(text)
        editor.diff(root, new)
        out = editor.result()
        if not same(parse(out).value, new):
            raise JsoncError("edited text does not match the requested value")
        with open(argv[4], "w", encoding="utf-8") as f:
            f.write(("﻿" if bom else "") + out)
        return 0
    sys.stderr.write(__doc__)
    return 2


if __name__ == "__main__":
    try:
        sys.exit(main(sys.argv))
    except (JsoncError, ValueError, OSError) as error:
        sys.stderr.write("jsonc_merge: %s\n" % error)
        sys.exit(1)
