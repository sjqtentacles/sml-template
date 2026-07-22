# sml-template

[![CI](https://github.com/sjqtentacles/sml-template/actions/workflows/ci.yml/badge.svg)](https://github.com/sjqtentacles/sml-template/actions/workflows/ci.yml)

A logic-light Mustache/Handlebars-style templating engine in pure Standard ML.
Interpolated values are HTML-escaped by default; a triple-brace tag emits raw,
unescaped output. Builds and tests on both **MLton** and **Poly/ML**.

HTML escaping is provided by [sml-html](https://github.com/sjqtentacles/sml-html)
(vendored, along with its `sml-buffer` dependency).

## Supported tags

| Tag | Meaning |
| --- | --- |
| `{{var}}` | Look up `var` in the context, render as an **HTML-escaped** string. |
| `{{{var}}}` | Render `var` **raw / unescaped**. (`{{&var}}` is also accepted.) |
| `{{#section}}...{{/section}}` | Render inner once if the value is truthy; once **per element** if it is a list (the element becomes the inner scope); skip if false/absent. |
| `{{^section}}...{{/section}}` | Inverted: render inner **only** if the value is falsy/empty/absent. |
| `{{! comment }}` | Removed from the output. |
| `{{a.b}}` | Dotted keys (bonus): descend into nested maps. `{{.}}` is the current scope value. |

A **missing key** renders as the empty string. Lookups walk a stack of `Map`
scopes, so an inner section can still see keys from its enclosing context (inner
scope shadows outer).

### Truthiness

`Bool b` -> `b`; `List xs` -> non-empty; `Null` -> false; `Str ""` -> false,
any other `Str` -> true; `Num _` and `Map _` -> true.

## Installation

```
smlpkg add github.com/sjqtentacles/sml-template
smlpkg sync
```

This package vendors its dependencies (`sml-html`, `sml-buffer`) under
`lib/github.com/sjqtentacles/`, so it builds standalone.

## Usage

```sml
open Template

(* The recursive context value type. *)
val ctx =
  Map [ ("name",  Str "Ada"),
        ("admin", Bool true),
        ("items", List [ Map [("k", Str "x")],
                         Map [("k", Str "y")] ]) ]

(* {{var}} is HTML-escaped; {{{var}}} is raw. *)
renderString "Hello {{name}}!" ctx
(* => "Hello Ada!" *)

renderString "{{x}}" (Map [("x", Str "<b>&\"")])
(* => "&lt;b&gt;&amp;&quot;" *)

renderString "{{{x}}}" (Map [("x", Str "<b>&\"")])
(* => "<b>&\"" *)

(* Sections iterate over lists; the element becomes the inner scope. *)
renderString "{{#items}}<{{k}}>{{/items}}" ctx
(* => "<x><y>" *)

(* Inverted sections render when falsy/empty/absent. *)
renderString "{{^items}}none{{/items}}" (Map [("items", List [])])
(* => "none" *)

(* Comments are dropped. *)
renderString "a{{! hidden }}b" (Map [])
(* => "ab" *)

(* Parse once, render many times. *)
val tmpl = parse "Hi {{name}}"
val out  = render tmpl (Map [("name", Str "Grace")])  (* "Hi Grace" *)
```

### API

```sml
datatype value = Str of string | Bool of bool | Num of int
               | List of value list | Map of (string * value) list | Null

type template                              (* compiled AST (abstract) *)
exception Parse of string                  (* malformed / mismatched tags *)

val parse        : string -> template
val render       : template -> value -> string
val renderString : string -> value -> string
```

## Example

`make example` builds and runs [`examples/demo.sml`](examples/demo.sml), which
renders variable interpolation, list sections, inverted sections, comments,
and dotted-key lookup (output is byte-identical under MLton and Poly/ML):

```
=== sml-template demo ===

-- variable interpolation (escaped vs raw) --
Hello, Alice &amp; Bob! Raw: <b>bold</b>

-- section: iterate over a list of maps --
  - apples x3
  - bread x1

-- inverted section: render only when falsy/absent --
Please log in.
Welcome back, Carol!

-- comments removed, dotted-key lookup --
User: Dave (admin)

-- renderString convenience --
2 + 3 = 5
```

## Testing

```
make test       # MLton
make test-poly  # Poly/ML
```

## License

MIT
