(* test.sml -- tests written BEFORE implementation (strict TDD). *)

structure Tests =
struct
  open Template

  fun rs tmpl ctx = renderString tmpl ctx

  (* Common contexts *)
  fun mapCtx pairs = Map pairs

  fun runAll () =
    let
      (* ---- Section: literal passthrough ---- *)
      val () = Harness.section "literal text"
      val () = Harness.checkString "plain text passthrough"
                 ("hello world", rs "hello world" (mapCtx []))
      val () = Harness.checkString "empty template"
                 ("", rs "" (mapCtx []))

      (* ---- Section: variable substitution ---- *)
      val () = Harness.section "variable substitution"
      val () = Harness.checkString "{{name}} from map"
                 ("Hi Ada", rs "Hi {{name}}" (mapCtx [("name", Str "Ada")]))
      val () = Harness.checkString "mixed literal + tags"
                 ("[Ada:42]",
                  rs "[{{name}}:{{age}}]"
                     (mapCtx [("name", Str "Ada"), ("age", Num 42)]))
      val () = Harness.checkString "bool value renders true/false"
                 ("flag=true",
                  rs "flag={{flag}}" (mapCtx [("flag", Bool true)]))

      (* ---- Section: missing key -> empty string ---- *)
      val () = Harness.section "missing key"
      val () = Harness.checkString "missing var is empty"
                 ("a..b", rs "a.{{nope}}.b" (mapCtx []))
      val () = Harness.checkString "Null var is empty"
                 ("x", rs "x{{n}}" (mapCtx [("n", Null)]))

      (* ---- Section: HTML escaping ---- *)
      val () = Harness.section "html escaping"
      val raw = "<b>&\""
      val () = Harness.checkString "{{x}} HTML-escapes"
                 ("&lt;b&gt;&amp;&quot;", rs "{{x}}" (mapCtx [("x", Str raw)]))
      val () = Harness.checkString "{{{x}}} is raw"
                 ("<b>&\"", rs "{{{x}}}" (mapCtx [("x", Str raw)]))
      val () = Harness.checkString "single quote escaped"
                 ("&#x27;", rs "{{x}}" (mapCtx [("x", Str "'")]))

      (* ---- Section: {{#section}} ---- *)
      val () = Harness.section "sections"
      val () = Harness.checkString "bool true renders once"
                 ("[in]", rs "[{{#ok}}in{{/ok}}]" (mapCtx [("ok", Bool true)]))
      val () = Harness.checkString "bool false skips"
                 ("[]", rs "[{{#ok}}in{{/ok}}]" (mapCtx [("ok", Bool false)]))
      val () = Harness.checkString "absent section skips"
                 ("[]", rs "[{{#ok}}in{{/ok}}]" (mapCtx []))
      val () = Harness.checkString "list iterates per element (scalar .)"
                 ("(a)(b)(c)",
                  rs "{{#items}}({{.}}){{/items}}"
                     (mapCtx [("items",
                               List [Str "a", Str "b", Str "c"])]))
      val () = Harness.checkString "list of maps, nested lookup"
                 ("<x><y>",
                  rs "{{#items}}<{{k}}>{{/items}}"
                     (mapCtx [("items",
                               List [ Map [("k", Str "x")],
                                      Map [("k", Str "y")] ])]))
      val () = Harness.checkString "empty list renders nothing"
                 ("", rs "{{#items}}x{{/items}}" (mapCtx [("items", List [])]))
      val () = Harness.checkString "section exposes outer scope too"
                 ("Ada:x",
                  rs "{{#items}}{{name}}:{{k}}{{/items}}"
                     (mapCtx [("name", Str "Ada"),
                              ("items", List [ Map [("k", Str "x")] ])]))

      (* ---- Section: {{^section}} inverted ---- *)
      val () = Harness.section "inverted sections"
      val () = Harness.checkString "inverted on empty list renders"
                 ("[none]",
                  rs "[{{^items}}none{{/items}}]"
                     (mapCtx [("items", List [])]))
      val () = Harness.checkString "inverted on absent renders"
                 ("[none]", rs "[{{^items}}none{{/items}}]" (mapCtx []))
      val () = Harness.checkString "inverted on bool false renders"
                 ("[none]",
                  rs "[{{^ok}}none{{/ok}}]" (mapCtx [("ok", Bool false)]))
      val () = Harness.checkString "inverted on truthy skips"
                 ("[]",
                  rs "[{{^ok}}none{{/ok}}]" (mapCtx [("ok", Bool true)]))
      val () = Harness.checkString "inverted on non-empty list skips"
                 ("[]",
                  rs "[{{^items}}none{{/items}}]"
                     (mapCtx [("items", List [Str "a"])]))

      (* ---- Section: numbers ---- *)
      val () = Harness.section "numbers"
      fun num (name, expected, src, i) =
        Harness.checkString name (expected, rs src (mapCtx [("n", Num i)]))
      val () = num ("negative number, escaped", "-5", "{{n}}", ~5)
      val () = num ("negative number, raw", "-5", "{{{n}}}", ~5)
      val () = num ("minus one", "-1", "{{n}}", ~1)
      val () = num ("zero", "0", "{{n}}", 0)
      val () = num ("positive number", "42", "{{n}}", 42)
      val () = num ("smallest 32-bit number", "-2147483648", "{{n}}", ~2147483648)
      val () = Harness.checkString "{{.}} over numbers; a string keeps its ~"
                 ("-5,0,~5,",
                  rs "{{#l}}{{.}},{{/l}}"
                     (mapCtx [("l", List [Num ~5, Num 0, Str "~5"])]))

      (* ---- Section: comments ---- *)
      val () = Harness.section "comments"
      val () = Harness.checkString "comment produces no output"
                 ("ab", rs "a{{! this is hidden }}b" (mapCtx []))
      val () = Harness.checkString "comment with braces inside-ish"
                 ("XY", rs "X{{! drop me }}Y" (mapCtx []))

      (* ---- Section: dotted keys (bonus) ---- *)
      val () = Harness.section "dotted keys (bonus)"
      val () = Harness.checkString "{{a.b}} resolves nested map"
                 ("deep",
                  rs "{{a.b}}"
                     (mapCtx [("a", Map [("b", Str "deep")])]))

      (* ---- Section: whitespace / multiple tags ---- *)
      val () = Harness.section "misc"
      val () = Harness.checkString "two vars adjacent"
                 ("ab", rs "{{a}}{{b}}" (mapCtx [("a", Str "a"), ("b", Str "b")]))
      val () = Harness.checkString "var with surrounding spaces in tag"
                 ("Ada", rs "{{  name  }}" (mapCtx [("name", Str "Ada")]))
    in
      ()
    end

  fun run () = (Harness.reset (); runAll (); Harness.run ())
end
