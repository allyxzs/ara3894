# Guía de Transporte Accesible · ARA 3894

![demo](assets/demo.gif)

[English](README.md) · [Português](README.pt-BR.md) · [Español](README.es.md)

<img src="assets/logo.svg" width="84" align="right" alt="Guía de Transporte Accesible logo">

**Guía interactiva de buenas prácticas de transporte accesible con ejemplos y preguntas frecuentes.** Crystal, local-first, trilingual (EN/PT/ES).

## Qué hace

Guía interactiva de buenas prácticas de transporte accesible con ejemplos y preguntas frecuentes. La demo es offline y determinista: misma entrada, misma salida, siempre.

- Los ejemplos de buena práctica deben mostrar el antes y el después, no solo la regla.
- Las preguntas frecuentes nacen mejor de preguntas reales de la gente.
- El lenguaje claro es una función de accesibilidad, no una simplificación gratuita.
- Vincula cada recomendación a una forma de probarla con las personas afectadas.

![Captura de la interfaz](assets/print.png)

## Cómo ejecutarlo

Necesitas [Crystal](https://crystal-lang.org/install/) 1.10+ (sin shards, solo stdlib).

```sh
make demo     # deterministic demo
make serve    # web UI + API
make check    # format, specs, demo, chart diff, build
```

Luego abre <http://127.0.0.1:38940> — EN by default, PT/ES in the selector (preference saved).

## Ejemplo real (demo determinista)

Entradas (see `exemplo/entrada.json`):

- **Temas de la guía** = `16.0`
- **Minutos por tema** = `43.0`
- **Preguntas frecuentes** = `20.0`
- **Ejemplos resueltos** = `10.0`

Salidas:

- **Tiempo de lectura (min)**: `688.0`
- **Temas + preguntas + ejemplos**: `46.0`
- **Ejemplos por tema**: `0.62`
- **Tiempo de lectura (horas)**: `11.47`

```console
$ ./bin/ara3894 demo
Accessible Transport Guide
{"agent": "ara3894", "name": "Accessible Transport Guide", "inputs": [16.0, 43.0, 20.0, 10.0], "result": [688.0, 46.0, 0.62, 11.47]}
$ ./bin/ara3894 calculate 16.0 43.0 20.0 10.0 3
```

![Cifra principal por variante](assets/grafico.svg)

## API

| Route | Description |
|---|---|
| `GET /` | Trilingual web UI |
| `GET /api/health` | `{"ok":true,"agent":"ara3894","port":38940}` |
| `GET /api/demo` | Deterministic demo as JSON |
| `POST /api/calculate` | `{"a":..,"b":..,"c":..,"d":..,"variant":1}` → result JSON |

## Arquitectura

Programa Crystal único: núcleo de cálculo puro, CLI y `HTTP::Server` de la stdlib solo en `127.0.0.1`. La página trilingüe (EN por defecto, PT, ES, preferencia guardada en `localStorage`) va incrustada en el binario; la misma fórmula corre en el navegador, la CLI y `POST /api/calculate`, y las specs fijan los tres a los mismos números.

## Privacidad

Local y privado: sin cuenta, sin nube, sin telemetría, sin peticiones externas. Tus números nunca salen de esta máquina.

## Límites honestos

Ayuda de planificación y práctica, no auditoría profesional de accesibilidad ni consejo de salud: cada número lo escribes tú, la demo es determinista sin conexión y ninguna tecnología de apoyo, lector de pantalla, subtitulado o servicio de lengua de señas corre dentro de este agente. La accesibilidad real se verifica con personas con discapacidad usando su propia tecnología; los deberes legales (por ejemplo afirmaciones de conformidad WCAG o la ley local de accesibilidad) piden profesionales cualificados y fuentes oficiales.

## Pruebas

`make check` corre `crystal tool format --check`, `crystal spec` (matemática del núcleo, variante, validación, página trilingüe, ejemplo de accesibilidad - enlace de salto, foco visible, aria-live, movimiento reducido, textos alternativos - READMEs enlazados, gráfico determinista), la demo, diff del gráfico y build limpio.

## Licencia

MIT © 2026 allyxzs. Part of the ARA family (38xx · Accessibility, Inclusion & Independent Living).
