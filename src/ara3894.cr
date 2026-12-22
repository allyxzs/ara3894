# Accessible Transport Guide (ARA 3894) - interactive guide to accessible transport good practices with examples and frequently asked questions
# Local-first Crystal agent: core + CLI + stdlib HTTP server on 127.0.0.1:38940.
require "http/server"
require "json"

module Ara3894
  VERSION         = "0.1.0"
  PORT            = 38940
  NAME_EN         = "Accessible Transport Guide"
  NAME_PT         = "Guia de Transporte Acessível"
  NAME_ES         = "Guía de Transporte Accesible"
  DEFAULTS        = [16.0, 43.0, 20.0, 10.0]
  VARIANT_FACTORS = [0.85, 1.0, 1.2, 1.45, 0.7]

  # Pure calculation core. Inputs a..d and a mode/variant index (0..4);
  # returns the four headline figures shown in the UI, CLI and API.
  def self.calculate(a : Float64, b : Float64, c : Float64, d : Float64, variant : Int32 = 1) : Array(Float64)
    raise ArgumentError.new("inputs must be >= 0") if [a, b, c, d].any? { |x| x < 0 }
    raise ArgumentError.new("variant must be 0..4") unless (0..4).includes?(variant)
    f = VARIANT_FACTORS[variant]
    [a * b * f, a + c + d, a > 0 ? d / a : 0.0, a * b * f / 60.0]
  end

  def self.demo : Array(Float64)
    calculate(DEFAULTS[0], DEFAULTS[1], DEFAULTS[2], DEFAULTS[3], 1)
  end

  def self.result_json(values : Array(Float64)) : String
    JSON.build do |json|
      json.object do
        json.field "agent", "ara3894"
        json.field "name", NAME_EN
        json.field "inputs", DEFAULTS
        json.field "result", values.map { |v| v.round(2) }
      end
    end
  end

  # Deterministic SVG bar chart of the headline figure across the 5 variants.
  def self.grafico_svg : String
    values = (0..4).map { |v| calculate(DEFAULTS[0], DEFAULTS[1], DEFAULTS[2], DEFAULTS[3], v)[0] }
    max = values.max
    max = 1.0 if max <= 0
    bars = String.build do |io|
      values.each_with_index do |v, i|
        h = (v / max * 180).round(1)
        x = 60 + i * 110
        io << %(<rect x="#{x}" y="#{220 - h}" width="70" height="#{h}" rx="8" fill="#fdba74"/>)
        io << %(<text x="#{x + 35}" y="245" fill="#e8edf2" font-size="15" text-anchor="middle">#{v.round(2)}</text>)
      end
    end
    <<-SVG
    <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 640 270" width="640" height="270">
    <rect width="640" height="270" fill="#0b0f14"/>
    <text x="60" y="36" fill="#f4f6f8" font-size="20" font-family="sans-serif">ARA 3894 - headline figure by variant</text>
    #{bars}</svg>
    SVG
  end

  PAGE = <<-'HTML'
<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Accessible Transport Guide · ARA 3894</title><style>
:root{--acc:#fdba74;--bg:#0b0f14;--card:rgba(255,255,255,.055);--line:rgba(255,255,255,.14);--txt:#f4f6f8;--mut:#a7b3c0}
*{box-sizing:border-box}body{margin:0;font-family:system-ui,-apple-system,'Segoe UI',sans-serif;background:radial-gradient(900px 500px at 85% -10%,#fdba7433,transparent),var(--bg);color:var(--txt);padding:22px}
.wrap{max-width:1120px;margin:0 auto}header,.panel,.hero,.notes{background:var(--card);border:1px solid var(--line);border-radius:26px;padding:24px;backdrop-filter:blur(10px)}
h1{margin:.2em 0;font-size:clamp(26px,4.5vw,44px);line-height:1.05}.tag{color:var(--mut);max-width:62ch}.pill{display:inline-block;border:1px solid var(--acc);color:var(--acc);border-radius:999px;padding:4px 12px;font-size:13px;font-weight:700;letter-spacing:.06em}
.langs{display:flex;gap:8px;flex-wrap:wrap;margin-top:14px}.langs button{background:transparent;color:var(--txt);border:1px solid var(--line);border-radius:999px;padding:7px 16px;cursor:pointer;font-weight:700}.langs button.on{background:var(--acc);color:#10131a;border-color:var(--acc)}
label{display:block;margin:14px 0;color:var(--mut);font-size:14px}input,select{width:100%;margin-top:6px;background:rgba(0,0,0,.35);border:1px solid var(--line);border-radius:14px;color:var(--txt);padding:12px;font-size:17px}
.big{font-size:clamp(44px,8vw,76px);font-weight:850;color:var(--acc);line-height:1}.stats{display:grid;gap:14px;margin-top:16px}.stat{background:rgba(0,0,0,.28);border:1px solid var(--line);border-radius:20px;padding:16px}.stat span{color:var(--mut);font-size:13px;display:block;min-height:2.4em}.stat strong{font-size:28px}
.bar{height:8px;background:rgba(255,255,255,.1);border-radius:99px;margin-top:10px;overflow:hidden}.bar i{display:block;height:100%;background:linear-gradient(90deg,var(--acc),#fff8);width:40%;transition:width .35s}
.notes li{margin:9px 0;color:var(--mut)}footer{color:var(--mut);text-align:center;padding:20px;font-size:14px}.motif{float:right;opacity:.95}
.wrap{display:flex;flex-direction:column-reverse;gap:18px}.stats{grid-template-columns:repeat(4,1fr)}header{order:3}@media(max-width:760px){.stats{grid-template-columns:repeat(2,1fr)}}
:focus-visible{outline:3px solid var(--acc);outline-offset:3px;border-radius:6px}
.skip{position:absolute;left:-9999px;top:0;background:var(--acc);color:#10131a;padding:12px 20px;border-radius:0 0 14px 0;font-weight:800;z-index:9}
.skip:focus{left:0}
@media (prefers-reduced-motion:reduce){*{transition:none!important;animation:none!important}}
</style></head><body><a class="skip" href="#tool" data-i18n="skip"></a><div class="wrap">
<header><div class="motif"><svg viewBox="0 0 120 120" width="110" height="110" role="img" aria-label="puzzle motif"><path d="M34 28 h24 a10 10 0 1 1 12 0 h24 v24 a10 10 0 1 0 0 12 v28 H34Z" fill="none" stroke="#fdba74" stroke-width="7"/></svg></div><span class="pill">ARA 3894 · CRYSTAL</span>
<h1 data-i18n="name"></h1><p class="tag" data-i18n="tag"></p>
<div class="langs"><button data-lang="en">EN</button><button data-lang="pt">PT</button><button data-lang="es">ES</button></div></header>
<main id="tool"><section class="panel" aria-label="inputs"><label><span data-i18n="variant"></span><select id="variant"><option value="0" data-i18n="var0"></option><option value="1" data-i18n="var1"></option><option value="2" data-i18n="var2"></option><option value="3" data-i18n="var3"></option><option value="4" data-i18n="var4"></option></select></label><label><span data-i18n="in0"></span><input id="in0" type="number" step="any" min="0" value="16.0"></label><label><span data-i18n="in1"></span><input id="in1" type="number" step="any" min="0" value="43.0"></label><label><span data-i18n="in2"></span><input id="in2" type="number" step="any" min="0" value="20.0"></label><label><span data-i18n="in3"></span><input id="in3" type="number" step="any" min="0" value="10.0"></label></section>
<section class="hero"><span class="pill" data-i18n="result"></span><div class="big" id="big" aria-live="polite">–</div>
<div class="stats"><div class="stat"><span data-i18n="out0"></span><strong id="out0">–</strong><div class="bar"><i id="bar0"></i></div></div><div class="stat"><span data-i18n="out1"></span><strong id="out1">–</strong><div class="bar"><i id="bar1"></i></div></div><div class="stat"><span data-i18n="out2"></span><strong id="out2">–</strong><div class="bar"><i id="bar2"></i></div></div><div class="stat"><span data-i18n="out3"></span><strong id="out3">–</strong><div class="bar"><i id="bar3"></i></div></div></div></section>
<section class="notes"><h2 data-i18n="notes"></h2><ul><li data-i18n="note0"></li><li data-i18n="note1"></li><li data-i18n="note2"></li><li data-i18n="note3"></li></ul>
<p class="tag" data-i18n="a11y"></p><p class="tag"><span data-i18n="local"></span> · <span data-i18n="api"></span>: <code>/api/health</code> <code>/api/demo</code> <code>POST /api/calculate</code></p></section>
</main></div><footer>ARA 3894 · Accessible Transport · 127.0.0.1:38940</footer>
<script>
var I18N={"en": {"tag": "interactive guide to accessible transport good practices with examples and frequently asked questions", "calc": "Calculate", "variant": "Mode / variant", "result": "Result", "notes": "Accessibility notes", "skip": "Skip to the tool", "a11y": "This page is an example: measured accent contrast 11.4:1 on the background, full keyboard navigation, visible focus, alt text and reduced-motion support.", "local": "Local-first · no account · nothing leaves this machine", "api": "API on this port", "demo": "Deterministic demo", "name": "Accessible Transport Guide", "in0": "Guide topics", "out0": "Reading time (min)", "in1": "Minutes per topic", "out1": "Topics + FAQs + examples", "in2": "Frequently asked questions", "out2": "Examples per topic", "in3": "Worked examples", "out3": "Reading time (hours)", "var0": "Gentle pace", "var1": "Standard", "var2": "Focused", "var3": "Intensive", "var4": "Recovery", "note0": "Good practice examples should show the before and after, not only the rule.", "note1": "Frequently asked questions are best written from real questions people asked.", "note2": "Plain language is an accessibility feature, not a simplification for its own sake.", "note3": "Link every recommendation to a way to test it with the people affected."}, "pt": {"tag": "Guia interativo de boas práticas de transporte acessível com exemplos e perguntas frequentes", "calc": "Calcular", "variant": "Modo / variante", "result": "Resultado", "notes": "Notas de acessibilidade", "skip": "Pular para a ferramenta", "a11y": "Esta página é exemplo: contraste medido do destaque de 11.4:1 sobre o fundo, navegação completa por teclado, foco visível, textos alternativos e suporte a movimento reduzido.", "local": "Local e privado · sem conta · nada sai desta máquina", "api": "API nesta porta", "demo": "Demo determinística", "name": "Guia de Transporte Acessível", "in0": "Tópicos do guia", "out0": "Tempo de leitura (min)", "in1": "Minutos por tópico", "out1": "Tópicos + perguntas + exemplos", "in2": "Perguntas frequentes", "out2": "Exemplos por tópico", "in3": "Exemplos resolvidos", "out3": "Tempo de leitura (horas)", "var0": "Ritmo leve", "var1": "Padrão", "var2": "Focado", "var3": "Intensivo", "var4": "Recuperação", "note0": "Exemplos de boa prática devem mostrar o antes e o depois, não só a regra.", "note1": "Perguntas frequentes nascem melhor de perguntas reais que as pessoas fizeram.", "note2": "Linguagem simples é recurso de acessibilidade, não simplificação gratuita.", "note3": "Ligue cada recomendação a um jeito de testá-la com as pessoas afetadas."}, "es": {"tag": "guía interactiva de buenas prácticas de transporte accesible con ejemplos y preguntas frecuentes", "calc": "Calcular", "variant": "Modo / variante", "result": "Resultado", "notes": "Notas de accesibilidad", "skip": "Saltar a la herramienta", "a11y": "Esta página es un ejemplo: contraste medido del acento de 11.4:1 sobre el fondo, navegación completa por teclado, foco visible, textos alternativos y soporte de movimiento reducido.", "local": "Local y privado · sin cuenta · nada sale de esta máquina", "api": "API en este puerto", "demo": "Demo determinista", "name": "Guía de Transporte Accesible", "in0": "Temas de la guía", "out0": "Tiempo de lectura (min)", "in1": "Minutos por tema", "out1": "Temas + preguntas + ejemplos", "in2": "Preguntas frecuentes", "out2": "Ejemplos por tema", "in3": "Ejemplos resueltos", "out3": "Tiempo de lectura (horas)", "var0": "Ritmo suave", "var1": "Estándar", "var2": "Enfocado", "var3": "Intensivo", "var4": "Recuperación", "note0": "Los ejemplos de buena práctica deben mostrar el antes y el después, no solo la regla.", "note1": "Las preguntas frecuentes nacen mejor de preguntas reales de la gente.", "note2": "El lenguaje claro es una función de accesibilidad, no una simplificación gratuita.", "note3": "Vincula cada recomendación a una forma de probarla con las personas afectadas."}};
var FACTORS=[0.85,1.0,1.2,1.45,0.7];
function compute(a,b,c,d,f){return[a*b*f,a+c+d,a?d/a:0,a*b*f/60];}
function fmt(x){return (Math.round(x*100)/100).toLocaleString(undefined,{maximumFractionDigits:2});}
function run(){var v=[0,1,2,3].map(function(j){return parseFloat(document.getElementById('in'+j).value)||0;});
var f=FACTORS[parseInt(document.getElementById('variant').value,10)];
var r=compute(v[0],v[1],v[2],v[3],f);var mx=Math.max.apply(null,r.map(Math.abs).concat([1]));
document.getElementById('big').textContent=fmt(r[0]);
r.forEach(function(x,j){document.getElementById('out'+j).textContent=fmt(x);
document.getElementById('bar'+j).style.width=Math.min(100,Math.abs(x)/mx*100)+'%';});}
function setLang(l){if(!I18N[l])l='en';document.documentElement.lang=l==='pt'?'pt-BR':l;
try{localStorage.setItem('ara3894-lang',l);}catch(e){}
document.querySelectorAll('[data-i18n]').forEach(function(el){var k=el.getAttribute('data-i18n');
if(I18N[l][k])el.textContent=I18N[l][k];});
document.querySelectorAll('[data-lang]').forEach(function(b){b.classList.toggle('on',b.getAttribute('data-lang')===l);});}
document.querySelectorAll('[data-lang]').forEach(function(b){b.addEventListener('click',function(){setLang(b.getAttribute('data-lang'));});});
[0,1,2,3].forEach(function(j){document.getElementById('in'+j).addEventListener('input',run);});
document.getElementById('variant').addEventListener('change',run);
document.getElementById('variant').value='1';
var saved='en';try{saved=localStorage.getItem('ara3894-lang')||'en';}catch(e){}
setLang(saved);run();
</script></body></html>
HTML

  def self.serve
    server = HTTP::Server.new do |ctx|
      case {ctx.request.method, ctx.request.path}
      when {"GET", "/"}
        ctx.response.content_type = "text/html; charset=utf-8"
        ctx.response.print PAGE
      when {"GET", "/api/health"}
        ctx.response.content_type = "application/json"
        ctx.response.print %({"ok":true,"agent":"ara3894","port":#{PORT}})
      when {"GET", "/api/demo"}
        ctx.response.content_type = "application/json"
        ctx.response.print result_json(demo)
      when {"POST", "/api/calculate"}
        begin
          body = JSON.parse(ctx.request.body.not_nil!.gets_to_end)
          values = calculate(body["a"].as_f, body["b"].as_f, body["c"].as_f, body["d"].as_f,
            (body["variant"]?.try(&.as_i) || 1))
          ctx.response.content_type = "application/json"
          ctx.response.print result_json(values)
        rescue ex
          ctx.response.status_code = 400
          ctx.response.content_type = "application/json"
          ctx.response.print({"error" => ex.message}.to_json)
        end
      else
        ctx.response.status_code = 404
        ctx.response.print "not found"
      end
    end
    puts "ARA 3894 Accessible Transport Guide at http://127.0.0.1:#{PORT}"
    server.bind_tcp "127.0.0.1", PORT
    server.listen
  end

  def self.main(args : Array(String))
    lang = "en"
    args = args.reject do |arg|
      if arg.starts_with?("--lang=")
        lang = arg.split("=", 2)[1]
        true
      else
        false
      end
    end
    case args[0]?
    when "demo", nil
      name = {"pt" => NAME_PT, "es" => NAME_ES}.fetch(lang, NAME_EN)
      puts name
      puts result_json(demo)
    when "calculate"
      nums = args[1, 4].map(&.to_f)
      variant = args[5]?.try(&.to_i) || 1
      puts result_json(calculate(nums[0], nums[1], nums[2], nums[3], variant))
    when "grafico"
      path = args[1]? || "assets/grafico.svg"
      File.write(path, grafico_svg)
      puts "wrote #{path}"
    when "serve"
      serve
    when "--version", "version"
      puts "ara3894 #{VERSION}"
    else
      puts "usage: ara3894 [demo|calculate A B C D [VARIANT]|grafico [PATH]|serve|--version] [--lang=en|pt|es]"
    end
  end
end
