# K6 · Supported formats — правила под карточкой

## Свёрнут

- Одна строка высотой 24, и вся строка — кнопка: «Supported formats» (body-s, strong-muted) и через 4 шеврон 12 (мелкая
  мета, как текст рядом) — keyboard_arrow_down, в раскрытом виде keyboard_arrow_up.
- Один вид на все ширины: тот же компонент в дровере (536, тело 504) и в шторке (390 − 32 = 358).

## Раскрыт

- Под строкой через 8 — карточка во всю ширину колонки: радиус 12, заливка bg без обводки — один признак на контейнер,
  padding 12, gap 12.
- Три группы. В каждой подпись overline (Tektur 500 12/16, +8 %, верхний регистр, muted-fg), под ней через 8 ряд чипов с
  переносом, gap 4: Deep links — incy:// · happ:// · glitchvpn://; Server links — vless:// · hysteria2:// · awg://;
  Config files — [Interface] … · { "outbound" }.
- Чип: code-s (JetBrains Mono 12/16), padding 4 / 8 — высота 24, радиус 4, фон surface2; схемы ссылок — accent-blue,
  образцы файлов — fg.

## Ссылка на документацию

- Под группами, один раз: «Read more on glitch-vpn.github.io/docs ↗» в стиле ссылки F1 (UI-kit) — body-s, accent-blue,
  подчёркивание, стрелка arrow_outward 12; строка 24.
- glitch-vpn.github.io/docs — единственный адрес, который приложение отдаёт браузеру; открывается по явному нажатию,
  само приложение к нему не обращается.
