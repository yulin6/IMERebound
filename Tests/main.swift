let abc = Source(id: "layout.ABC", ascii: true, layout: true)
let us = Source(id: "layout.US", ascii: true, layout: true)
let pinyin = Source(id: "example.ime.pinyin", ascii: false, layout: false)
let kana = Source(id: "example.ime.kana", ascii: false, layout: false)
let latin = Source(id: "example.ime.latin", ascii: true, layout: false)
var checks = 0

func run(_ name: String, _ steps: [(Double, Source?, Bool, String?)]) {
    var state = Recovery()
    for (t, source, secure, expected) in steps {
        let actual = state.observe(source, secure: secure, at: t)
        precondition(actual == expected, "\(name) @ \(t): got \(String(describing: actual))")
        checks += 1
    }
    print("PASS", name)
}

for original in [pinyin, kana, latin] {
    for fallback in [abc, us] {
        run("restore \(original.id) from \(fallback.id)", [
            (0, original, false, nil), (1, fallback, true, nil),
            (1.5, fallback, true, nil), (2, fallback, false, nil),
            (2.08, fallback, false, original.id), (2.09, original, false, nil),
            (3, fallback, false, nil)
        ])
    }
}
run("notification before secure flag", [
    (0, kana, false, nil), (1, abc, false, nil), (1.12, abc, true, nil),
    (2, abc, false, nil), (2.08, abc, false, kana.id)
])
run("secure flag before notification and brief interruption", [
    (0, pinyin, false, nil), (1, pinyin, true, nil), (1.1, abc, true, nil),
    (1.11, abc, false, nil), (1.12, abc, true, nil), (2, abc, false, nil),
    (2.08, abc, false, pinyin.id)
])
run("manual English choice and startup inside secure input", [
    (0, abc, true, nil), (1, abc, false, nil), (1.2, abc, false, nil),
    (2, pinyin, false, nil), (3, abc, false, nil), (4, abc, true, nil),
    (5, abc, false, nil), (5.2, abc, false, nil)
])
run("manual override, then restoration by macOS", [
    (0, kana, false, nil), (1, abc, true, nil), (2, abc, false, nil),
    (2.03, pinyin, false, nil), (2.12, pinyin, false, nil),
    (3, us, true, nil), (4, pinyin, false, nil), (5, us, false, nil)
])
run("bounded retries and missing samples", [
    (0, kana, false, nil), (1, abc, true, nil), (2, nil, false, nil),
    (2.1, abc, false, kana.id), (2.12, abc, false, nil),
    (2.35, abc, false, kana.id), (2.60, abc, false, kana.id),
    (2.85, abc, false, kana.id), (3.1, abc, false, nil)
])
run("different fallback picked by user", [
    (0, pinyin, false, nil), (1, abc, true, nil), (2, us, false, nil),
    (2.2, us, false, nil)
])
run("different input modes in one IME", [
    (0, kana, false, nil), (1, latin, true, nil), (2, latin, false, nil),
    (2.1, latin, false, kana.id)
])
print("Passed \(checks) checks")
