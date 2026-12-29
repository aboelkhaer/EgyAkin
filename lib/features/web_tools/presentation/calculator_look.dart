import 'dart:convert';

/// Whether [path] or [tool] opens the calculators.
bool isCalculatorTool({String? tool, String? path}) {
  if (tool == 'calculators') return true;
  final segments = Uri.tryParse(path ?? '')?.pathSegments ?? const <String>[];
  return segments.contains('calculators');
}

/// The id of the style element the app adds to a calculator page.
const calculatorLookId = 'egyakin-calculator-look';

/// Puts [calculatorLookCss] on a calculator page. Other pages are left alone.
String get calculatorLookScript =>
    '''
(function () {
  if (!document.querySelector('.calc-page') || document.getElementById('$calculatorLookId')) return;
  var style = document.createElement('style');
  style.id = '$calculatorLookId';
  style.textContent = ${jsonEncode(calculatorLookCss)};
  document.head.appendChild(style);
})();
''';

String _icon(String body, [String color = 'black']) {
  final svg =
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" '
      'stroke="$color" stroke-width="2" stroke-linecap="round" '
      'stroke-linejoin="round">$body</svg>';
  return 'url("data:image/svg+xml,${Uri.encodeComponent(svg)}")';
}

/// The app's look for the calculator pages. Only how they are drawn changes.
final String calculatorLookCss =
    '''
html[data-tools-page]:has(.calc-page) {
  --paper: #FBF8F2; --surface: #FFFFFF; --rule: #E4DCCD; --line: #D9D0C0; --muted: #6A6470;
  --a-inset: #FBF8F2; --a-tint: rgb(195 18 47 / .08); --a-edge: rgb(228 220 205 / .9);
  --a-shadow: 0 10px 28px rgb(65 19 31 / .07), 0 1px 3px rgb(65 19 31 / .05);
  --a-focus: #1D5BD8; --a-wine: linear-gradient(135deg, #2D0D16, #81202F);
  --a-panel: radial-gradient(120% 140% at 100% 80%, rgb(195 18 47 / .32), transparent 60%), linear-gradient(180deg, #24090F, #41131F 50%, #5E1626);
  --a-calc: ${_icon('<rect x="4" y="2" width="16" height="20" rx="2"/><path d="M8 6h8M8 11h.01M12 11h.01M16 11h.01M8 15h.01M12 15h.01M16 15v3M8 19h4"/>')};
  --a-chart: ${_icon('<path d="M3 3v18h18"/><path d="m7 15 4-4 3 3 5-6"/>')};
  --a-chev: ${_icon('<path d="m9 6 6 6-6 6"/>')};
  --a-info: ${_icon('<circle cx="12" cy="12" r="9"/><path d="M12 11v5M12 8h.01"/>')};
  --a-check: ${_icon('<path d="m5 12 5 5 9-10"/>')};
  --a-down: ${_icon('<path d="m6 9 6 6 6-6"/>', '#C3122F')};
}
html[data-tools-page].theme-dark:has(.calc-page) {
  --ink: #F7F1EA; --text: #F7F1EA; --paper: #2A2527; --surface: #342E31; --rule: #463E42; --line: #564C51; --muted: #C4B8B4; --red: #FF6B7C;
  --a-inset: #3D363A; --a-tint: rgb(255 107 124 / .14); --a-edge: #463E42;
  --a-shadow: 0 10px 28px rgb(0 0 0 / .22);
  --a-focus: #7AA7FF; --a-wine: linear-gradient(135deg, #8A2234, #BE3C51);
  --a-down: ${_icon('<path d="m6 9 6 6 6-6"/>', '#FF6B7C')};
}
html[data-tools-page] .tools-main:has(> .calc-page) { padding-top: 14px; }
html[data-tools-page] .calc-page { --c-body: var(--muted); --c-grey: var(--muted); }

html[data-tools-page] .calc-intro {
  position: relative; overflow: hidden; display: grid; grid-template-columns: 48px minmax(0, 1fr);
  column-gap: 14px; align-items: center; margin: 0 0 14px; padding: 18px 16px; border-radius: 22px;
  background: var(--a-panel); color: #F6F2EA; box-shadow: 0 12px 28px rgb(65 19 31 / .22);
}
html[data-tools-page] .calc-intro::before {
  content: ""; grid-row: 1 / span 2; width: 48px; height: 48px; border-radius: 15px;
  background: #F6F2EA; -webkit-mask: var(--a-calc) center / 23px no-repeat; mask: var(--a-calc) center / 23px no-repeat;
  position: relative; z-index: 1;
}
html[data-tools-page] .calc-intro::after {
  content: ""; position: absolute; inset-inline-start: 16px; top: 50%; width: 48px; height: 48px; margin-top: -24px;
  border-radius: 15px; background: rgb(255 255 255 / .09); border: 1px solid rgb(255 255 255 / .14);
}
html[data-tools-page] .calc-intro h1 { grid-column: 2; align-self: end; margin: 0; font-size: 19px; line-height: 1.3; color: #F6F2EA; }
html[data-tools-page] .calc-intro p { grid-column: 2; align-self: start; margin: 4px 0 0; font-size: 13.5px; line-height: 1.5; color: #D8CFC6; }
html[data-tools-page] .calc-intro:not(:has(h1)) p { align-self: center; margin: 0; color: #F6F2EA; font-size: 14px; }
html[data-tools-page] .calc-intro:not(:has(h1))::before { grid-row: 1; }

html[data-tools-page] .calc-grid { gap: 14px; margin: 0 0 14px; background: none; border: 0; border-radius: 0; overflow: visible; box-shadow: none; align-items: start; }
html[data-tools-page] .calc-card,
html[data-tools-page].theme-dark .calc-results,
html[data-tools-page] .calc-risk,
html[data-tools-page] .calc-notes {
  background: var(--surface); border: 1px solid var(--a-edge); border-radius: 22px; box-shadow: var(--a-shadow);
  padding: 16px;
}
html[data-tools-page] .calc-step,
html[data-tools-page] .calc-results .calc-step { gap: 10px; margin: 0 0 16px; font-size: 16px; font-weight: 700; color: var(--ink); }
html[data-tools-page] .calc-step span { width: 32px; height: 32px; border: 0; border-radius: 11px; background: var(--a-wine); color: #fff; font-size: 12px; font-weight: 600; }

html[data-tools-page] .calc-field { gap: 7px; margin: 0 0 14px; }
html[data-tools-page] .calc-field > label,
html[data-tools-page] .calc-field legend { font-size: 13.5px; font-weight: 600; line-height: 1.4; }
html[data-tools-page] .calc-field legend { margin-bottom: 7px; }
html[data-tools-page] .calc-field small { display: inline-block; margin-inline-start: 4px; padding: 0 7px; border-radius: 99px; background: var(--a-inset); border: 1px solid var(--a-edge); font-size: 11px; line-height: 18px; font-weight: 500; }

html[data-tools-page] .calc-input { gap: 0; border: 1px solid var(--line); border-radius: 14px; background: var(--a-inset); overflow: hidden; transition: border-color .15s, box-shadow .15s; }
html[data-tools-page] .calc-input:focus-within { border-color: var(--a-focus); box-shadow: 0 0 0 3px color-mix(in srgb, var(--a-focus) 20%, transparent); background: var(--surface); }
html[data-tools-page] .calc-input:has(input[aria-invalid="true"]) { border-color: var(--red); box-shadow: 0 0 0 3px color-mix(in srgb, var(--red) 16%, transparent); }
html[data-tools-page] .calc-input input { min-height: 50px; padding: 10px 14px; border: 0; border-radius: 0; background: transparent; outline: none; font-weight: 600; font-variant-numeric: tabular-nums; }
html[data-tools-page] .calc-input input[aria-invalid="true"] { outline: none; }
html[data-tools-page] .calc-input .calc-unit { align-self: stretch; display: flex; align-items: center; padding: 0 12px; border-inline-start: 1px solid var(--a-edge); font-size: 12.5px; font-weight: 600; white-space: nowrap; }
html[data-tools-page] .calc-input select {
  -webkit-appearance: none; appearance: none; min-height: 50px; padding: 10px 32px 10px 12px; border: 0; border-left: 1px solid var(--a-edge); border-radius: 0;
  background-color: var(--a-tint); color: var(--red); font-size: 14px; font-weight: 700; outline: none; cursor: pointer;
  background-image: var(--a-down); background-position: right 10px center; background-size: 15px; background-repeat: no-repeat;
}
html[dir="rtl"][data-tools-page] .calc-input select { border-left: 0; border-right: 1px solid var(--a-edge); }
html[data-tools-page] .calc-input select option { background: var(--surface); color: var(--ink); }
html[data-tools-page] .calc-other-unit { border-radius: 12px; background: var(--a-tint); }

html[data-tools-page] .calc-choice { gap: 8px; }
html[data-tools-page] .calc-choice label { position: relative; justify-content: center; min-height: 50px; border-radius: 14px; background: var(--a-inset); font-weight: 600; transition: background .15s, border-color .15s; }
html[data-tools-page] .calc-choice input { position: absolute; opacity: 0; width: 1px; height: 1px; }
html[data-tools-page] .calc-choice label:has(input:checked),
html[data-tools-page].theme-dark .calc-choice label:has(input:checked) { border-color: transparent; background: var(--a-wine); color: #fff; box-shadow: 0 6px 14px rgb(65 19 31 / .2); }
html[data-tools-page] .calc-choice label:has(input:checked)::before { content: ""; width: 17px; height: 17px; background: currentColor; -webkit-mask: var(--a-check) center / contain no-repeat; mask: var(--a-check) center / contain no-repeat; }

html[data-tools-page] .calc-flag { gap: 12px; margin: 0 0 14px; padding: 10px 14px; border: 1px solid var(--line); border-radius: 14px; background: var(--a-inset); cursor: pointer; }
html[data-tools-page] .calc-flag:has(input:checked) { border-color: var(--red); background: var(--a-tint); }
html[data-tools-page] .calc-flag input { flex: none; width: 20px; height: 20px; margin: 0; }

html[data-tools-page] .calc-small-button { min-height: 46px; padding: 8px 16px; border: 1px solid var(--a-edge); border-radius: 14px; background: var(--a-inset); justify-content: center; }
html[data-tools-page] .calc-inputs > .calc-small-button { display: flex; width: 100%; margin: 0 0 12px; }
html[data-tools-page] .calc-inputs > [data-from-creatinine-open] { border-color: color-mix(in srgb, var(--red) 28%, transparent); background: var(--a-tint); color: var(--red); }
html[data-tools-page] .calc-inputs > [type="reset"] { margin: 4px 0 0; }
html[data-tools-page] .calc-from-creatinine { margin: 0 0 14px; padding: 14px; border: 1px dashed color-mix(in srgb, var(--red) 35%, transparent); border-radius: 16px; background: color-mix(in srgb, var(--red) 3%, var(--surface)); }

html[data-tools-page] .calc-results p[data-calculator-waiting] { display: grid; justify-items: center; gap: 10px; margin: 0; padding: 20px 16px; border: 1px dashed var(--line); border-radius: 16px; background: var(--a-inset); font-size: 14px; line-height: 1.55; text-align: center; }
html[data-tools-page] .calc-results p[data-calculator-waiting]::before { content: ""; width: 28px; height: 28px; background: var(--red); -webkit-mask: var(--a-chart) center / contain no-repeat; mask: var(--a-chart) center / contain no-repeat; }
html[data-tools-page] .calc-results dl { gap: 8px; border: 0; }
html[data-tools-page] .calc-results [data-output-row] { padding: 12px 14px; border: 1px solid var(--a-edge); border-radius: 16px; background: var(--a-inset); }
html[data-tools-page] .calc-results dd { font-size: 24px; }
html[data-tools-page] .calc-results [data-output-row].is-lead { padding: 16px; border: 0; border-radius: 18px; background: var(--a-panel); box-shadow: 0 10px 22px rgb(65 19 31 / .2); }
html[data-tools-page] .calc-results .is-lead dt,
html[data-tools-page] .calc-results .is-lead dd span { color: #D8CFC6; }
html[data-tools-page] .calc-results .is-lead dd,
html[data-tools-page] .calc-results .is-lead.is-open dd { color: #fff; }
html[data-tools-page] .calc-results .is-lead.is-empty dd { color: #D8CFC6; }
html[data-tools-page] .calc-results .is-lead dd { font-size: clamp(2.1rem, 9cqi, 3rem); }
html[data-tools-page] .calc-results .is-words dd { font-size: 18px; }
html[data-tools-page] .calc-results .is-lead.is-words dd { font-size: clamp(1.35rem, 5cqi, 1.9rem); }
html[data-tools-page] .calc-results .is-empty dd,
html[data-tools-page] .calc-results .is-lead.is-empty dd,
html[data-tools-page] .calc-results .is-open:not(.is-lead) dd { font-size: 15px; }
html[data-tools-page] .calc-results .is-lead.is-open dd { font-size: 18px; }
html[data-tools-page] .calc-results .calc-unchecked { margin-top: 10px; border: 0; border-radius: 14px; background: var(--a-tint); font-size: 14px; line-height: 1.6; }
html[data-tools-page] .calc-review-note { margin: 10px 0 0; padding: 12px 14px; border-radius: 14px; background: var(--a-inset); border: 1px solid var(--a-edge); font-size: 13.5px; line-height: 1.55; color: var(--muted); }
html[data-tools-page] .calc-copy { margin-top: 12px; }
html[data-tools-page] .calc-copy .calc-small-button { flex: 1 1 100%; border: 0; background: var(--a-wine); color: #fff; }
html[data-tools-page] .calc-copy .calc-small-button svg { color: #fff; }

html[data-tools-page] .calc-related { margin-top: 18px; padding-top: 16px; border-top: 1px solid var(--a-edge); }
html[data-tools-page] .calc-related h3 { margin-bottom: 10px; font-weight: 700; }
html[data-tools-page] .calc-related a { gap: 12px; min-height: 54px; padding: 8px 12px 8px 8px; border: 1px solid var(--a-edge); border-radius: 15px; background: var(--a-inset); }
html[dir="rtl"][data-tools-page] .calc-related a { padding: 8px 8px 8px 12px; }
html[data-tools-page] .calc-related svg { box-sizing: content-box; padding: 9px; border-radius: 11px; background: var(--a-tint); color: var(--red); }
html[data-tools-page] .calc-related a::after { content: ""; flex: none; width: 18px; height: 18px; margin-inline-start: auto; background: var(--muted); -webkit-mask: var(--a-chev) center / contain no-repeat; mask: var(--a-chev) center / contain no-repeat; }
html[dir="rtl"][data-tools-page] .calc-related a::after { transform: scaleX(-1); }

html[data-tools-page] .calc-risk { margin: 0 0 14px; }
html[data-tools-page] .calc-risk h2 { font-size: 16px; }
html[data-tools-page] .calc-risk td { border-radius: 11px; }

html[data-tools-page] .calc-notes { margin: 0; font-size: 13.5px; line-height: 1.7; }
html[data-tools-page] .calc-notes h2 { display: flex; align-items: center; gap: 10px; font-size: 16px; }
html[data-tools-page] .calc-notes h2::before { content: ""; flex: none; width: 20px; height: 20px; background: var(--red); -webkit-mask: var(--a-info) center / contain no-repeat; mask: var(--a-info) center / contain no-repeat; }
html[data-tools-page] .calc-notes .calc-sources { display: grid; gap: 6px; padding: 0; list-style: none; }
html[data-tools-page] .calc-notes .calc-sources a { display: block; padding: 9px 12px; border-radius: 12px; background: var(--a-inset); border: 1px solid var(--a-edge); font-size: 13px; font-weight: 600; text-decoration: none; }

html[data-tools-page] .calc-list { gap: 20px; }
html[data-tools-page] .calc-list h2 { font-size: 14px; color: var(--ink); letter-spacing: 0; text-transform: none; }
html[data-tools-page] .calc-list a { border: 1px solid var(--a-edge); border-radius: 18px; box-shadow: var(--a-shadow); }

@container (max-width: 760px) {
  html[data-tools-page] .calc-bar { min-height: 56px; border-radius: 16px; background: var(--a-panel); box-shadow: 0 10px 24px rgb(36 9 15 / .35); }
}
''';
