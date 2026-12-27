# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

import bisect
import math

CSS = """
@keyframes ct-d-sheet{0%{transform:translateY(100%);animation-timing-function:ease-out}7.5%{transform:translateY(0);animation-timing-function:linear}70%{transform:translateY(0);animation-timing-function:ease-in}75%,100%{transform:translateY(100%)}}
@keyframes ct-d-sheet-scrim{0%{opacity:0;animation-timing-function:ease-out}7.5%{opacity:1;animation-timing-function:linear}70%{opacity:1;animation-timing-function:ease-in}75%,100%{opacity:0}}
@keyframes ct-d-swipe{0%,8%{transform:translateY(0);animation-timing-function:linear}25%{transform:translateY(18px);animation-timing-function:ease-out}28.33%,40%{transform:translateY(0);animation-timing-function:linear}55%{transform:translateY(45px);animation-timing-function:ease-in}58.33%,85%{transform:translateY(100%);animation-timing-function:ease-out}90%,100%{transform:translateY(0)}}
@keyframes ct-d-swipe-scrim{0%,55%{opacity:1;animation-timing-function:ease-in}58.33%,85%{opacity:0;animation-timing-function:ease-out}90%,100%{opacity:1}}
@keyframes ct-d-finger{0%,6%{opacity:0}8%,25%{opacity:.4}27%,38%{opacity:0}40%,55%{opacity:.4}57%,100%{opacity:0}}
@keyframes ct-d-step-h{0%,40%{height:80px;animation-timing-function:ease-out}45%,90%{height:112px;animation-timing-function:ease-out}95%,100%{height:80px}}
@keyframes ct-d-step-a{0%,40%{opacity:1;animation-timing-function:ease-out}45%,90%{opacity:0;animation-timing-function:ease-out}95%,100%{opacity:1}}
@keyframes ct-d-step-b{0%,40%{opacity:0;animation-timing-function:ease-out}45%,90%{opacity:1;animation-timing-function:ease-out}95%,100%{opacity:0}}
@keyframes ct-d-dialog{0%{opacity:0;transform:scale(.96);animation-timing-function:ease-out}5%,75%{opacity:1;transform:scale(1);animation-timing-function:ease-in}78.75%,100%{opacity:0;transform:scale(1)}}
@keyframes ct-d-dialog-scrim{0%{opacity:0;animation-timing-function:ease-out}5%,75%{opacity:1;animation-timing-function:ease-in}78.75%,100%{opacity:0}}
@keyframes ct-d-scrim{0%{opacity:0;animation-timing-function:ease-out}10%,70%{opacity:1;animation-timing-function:ease-in}76.67%,100%{opacity:0}}
@keyframes ct-d-reduced{0%{opacity:0}3.75%,70%{opacity:1}73.75%,100%{opacity:0}}
"""



class Curve:
    """progress(share) over a move's share of time in [0, 1]; extras are shares that must be stops."""

    def __init__(self, progress, steps, extras=()):
        self.progress, self.steps, self.extras = progress, steps, extras

    def first_share(self, value, scan=4000):
        previous = 0.0
        for i in range(1, scan + 1):
            share = i / scan
            if self.progress(share) >= value:
                lo, hi = previous, share
                for _ in range(60):
                    mid = (lo + hi) / 2
                    lo, hi = (mid, hi) if self.progress(mid) < value else (lo, mid)
                return (lo + hi) / 2
            previous = share
        raise ValueError(value)


def bezier(x1, y1, x2, y2, steps=12):
    def coord(t, a, b):
        u = 1 - t
        return 3 * u * u * t * a + 3 * u * t * t * b + t ** 3

    def progress(share):
        if share <= 0 or share >= 1:
            return min(max(share, 0.0), 1.0)
        lo, hi = 0.0, 1.0
        for _ in range(60):
            mid = (lo + hi) / 2
            lo, hi = (mid, hi) if coord(mid, x1, x2) < share else (lo, mid)
        return coord((lo + hi) / 2, y1, y2)

    return Curve(progress, steps)


SPRING_ZETA, SPRING_OMEGA, SPRING_SPAN = 0.6, 16.0, 0.5
SPRING_OMEGA_D = SPRING_OMEGA * math.sqrt(1 - SPRING_ZETA ** 2)


def spring_progress(seconds):
    decay = math.exp(-SPRING_ZETA * SPRING_OMEGA * seconds)
    ratio = SPRING_ZETA / math.sqrt(1 - SPRING_ZETA ** 2)
    return 1 - decay * (math.cos(SPRING_OMEGA_D * seconds) + ratio * math.sin(SPRING_OMEGA_D * seconds))


SPRING_PEAK = math.pi / SPRING_OMEGA_D
SPRING_UNDERSHOOT = 2 * math.pi / SPRING_OMEGA_D
SPRING = Curve(lambda share: spring_progress(share * SPRING_SPAN), 20,
               extras=(SPRING_PEAK / SPRING_SPAN, SPRING_UNDERSHOOT / SPRING_SPAN))
EASE = bezier(0.32, 0.72, 0, 1)
EASE_OUT = bezier(0, 0, 0.58, 1)
LINEAR = Curve(lambda share: share, 1)


class Prop:
    """A value that holds `start` until a move; each move is (t0, t1, curve, v0, v1), clamped to [lo, hi]."""

    def __init__(self, start, *moves, lo=float('-inf'), hi=float('inf')):
        self.start, self.moves, self.lo, self.hi = start, moves, lo, hi

    def clamp(self, v):
        return min(max(v, self.lo), self.hi)

    @staticmethod
    def raw(t0, t1, curve, v0, v1, t):
        return v0 + (v1 - v0) * curve.progress((t - t0) / (t1 - t0))

    def at(self, t):
        value = self.start
        for t0, t1, curve, v0, v1 in self.moves:
            if t < t0:
                break
            value = v1 if t >= t1 else self.raw(t0, t1, curve, v0, v1, t)
        return self.clamp(value)

    def times(self, scan=2000):
        """Every sample of every move, plus each instant the unclamped value crosses a clamp bound."""
        out = []
        for move in self.moves:
            t0, t1, curve = move[:3]
            out += [t0 + (t1 - t0) * i / curve.steps for i in range(curve.steps + 1)]
            out += [t0 + (t1 - t0) * share for share in curve.extras]
            for bound in (self.lo, self.hi):
                if math.isinf(bound):
                    continue
                for i in range(scan):
                    a, b = t0 + (t1 - t0) * i / scan, t0 + (t1 - t0) * (i + 1) / scan
                    if (self.raw(*move, a) - bound) * (self.raw(*move, b) - bound) < 0:
                        for _ in range(50):
                            mid = (a + b) / 2
                            same = (self.raw(*move, a) - bound) * (self.raw(*move, mid) - bound) > 0
                            a, b = (mid, b) if same else (a, mid)
                        out.append((a + b) / 2)
        return out


def num(v, digits=3):
    text = f'{v:.{digits}f}'.rstrip('0').rstrip('.')
    return '0' if text in ('', '-0') else text


def keyframe_rule(name, duration, stops):
    kept = [s for i, s in enumerate(stops) if i in (0, len(stops) - 1) or not (stops[i - 1][1] == s[1] == stops[i + 1][1])]
    body = ''.join(f'{num(t / duration * 100, 4)}%{{{css}}}' for t, css in kept)
    return f'@keyframes {name}{{{body}}}\n'


def emit(name, duration, props, render):
    """props: {key: Prop}; render(values) -> css declarations. Stops are linear between samples."""
    times = sorted({0.0, duration, *(t for p in props.values() for t in p.times())})
    return keyframe_rule(name, duration, [(t, render({k: p.at(t) for k, p in props.items()})) for t in times])


def emit_at(name, duration, times, render_at):
    times = sorted({0.0, duration, *(round(t, 6) for t in times)})
    return keyframe_rule(name, duration, [(t, render_at(t)) for t in times])


def settling(omega, span, past=0.0):
    """F14's drawer springs: no bounce, `past` the share of the way aimed beyond the end."""
    def progress(share):
        t = share * span * omega
        return 1.0 if share >= 1 else min(1.0, (1 + past) * (1 - (1 + t) * math.exp(-t)))
    return Curve(progress, 16)


DRAWER_S, DRAWER_OUT = 4, 2.8
DRAWER = Prop(0, (0, 0.53, settling(16, 0.53), 0, 1), (DRAWER_OUT, DRAWER_OUT + 0.18, settling(22, 0.18, 0.1), 1, 0))
DRAWER_SCRIM = Prop(0, (0, 0.47, settling(14, 0.47), 0, 1), (DRAWER_OUT, DRAWER_OUT + 0.37, settling(18, 0.37), 1, 0))
CSS += emit('ct-d-drawer', DRAWER_S, {'x': DRAWER}, lambda v: f"transform:translateX({num(100 - 100 * v['x'])}%)")
CSS += emit('ct-d-drawer-scrim', DRAWER_S, {'o': DRAWER_SCRIM}, lambda v: f"opacity:{num(v['o'])}")


# The F3 toggler, in its track's coordinates: the knob's edges run between the insets, and a press widens
# the knob by a third, rounded to whole pixels.
TOGGLE_W, TOGGLE_H, TOGGLE_KNOB, TOGGLE_INSET, TOGGLE_PRESSED = 36, 20, 16, 2, 21
TOGGLE_START, TOGGLE_END = TOGGLE_INSET, TOGGLE_W - TOGGLE_INSET
TOGGLE_TRAVEL = TOGGLE_END - TOGGLE_START - TOGGLE_KNOB


def knob_clip(left, right):
    """The knob between its edges, cut from a layer spanning the insets: a clip moves sub-pixel, where left and
    width snap to whole pixels before a scaled drawing magnifies each step."""
    return f'clip-path:inset(0px {num(TOGGLE_END - right)}px 0px {num(left - TOGGLE_START)}px round 999px)'


def knob(values):
    return knob_clip(values['L'], values['R'])


def opacity(values):
    return f"opacity:{num(values['o'])}"


def finger_slide(values):
    return f"opacity:{num(values['o'])};transform:translateX({num(values['x'])}px)"


def left_edge(start, *moves):
    return Prop(start, *moves, lo=TOGGLE_START, hi=TOGGLE_END - 4)


def right_edge(start, *moves):
    return Prop(start, *moves, lo=TOGGLE_START + 4, hi=TOGGLE_END)


def spring(t0, v0, v1):
    return (t0, t0 + SPRING_SPAN, SPRING, v0, v1)


def press(t0, v0, v1):
    return (t0, t0 + PRESS, EASE, v0, v1)


PRESS, CROSSFADE = 0.15, 0.2
SWITCH, BACK = 0.75, 2.55
TRACK = Prop(0, (SWITCH, SWITCH + CROSSFADE, EASE, 0, 1), (BACK, BACK + CROSSFADE, EASE, 1, 0))

KNOB_OFF_RIGHT, KNOB_ON_LEFT = TOGGLE_START + TOGGLE_KNOB, TOGGLE_END - TOGGLE_KNOB
PRESSED_OFF_RIGHT, PRESSED_ON_LEFT = TOGGLE_START + TOGGLE_PRESSED, TOGGLE_END - TOGGLE_PRESSED

TOGGLE = {
    'ct-t-a-knob': (3.6, {'L': left_edge(TOGGLE_START, spring(SWITCH, TOGGLE_START, KNOB_ON_LEFT),
                                         press(2.20, KNOB_ON_LEFT, PRESSED_ON_LEFT),
                                         spring(BACK, PRESSED_ON_LEFT, PRESSED_ON_LEFT - TOGGLE_TRAVEL)),
                          'R': right_edge(KNOB_OFF_RIGHT, press(0.40, KNOB_OFF_RIGHT, PRESSED_OFF_RIGHT),
                                          spring(SWITCH, PRESSED_OFF_RIGHT, PRESSED_OFF_RIGHT + TOGGLE_TRAVEL),
                                          spring(BACK, TOGGLE_END, KNOB_OFF_RIGHT))}, knob),
    'ct-t-a-finger-off': (3.6, {'o': Prop(0, (0.34, 0.40, LINEAR, 0, 0.4), (0.75, 0.81, LINEAR, 0.4, 0))}, opacity),
    'ct-t-a-finger-on': (3.6, {'o': Prop(0, (2.14, 2.20, LINEAR, 0, 0.4), (2.55, 2.61, LINEAR, 0.4, 0))}, opacity),
    'ct-t-track': (3.6, {'o': TRACK}, opacity),
    'ct-t-b-knob': (2.4, {'L': left_edge(TOGGLE_START),
                          'R': right_edge(KNOB_OFF_RIGHT, press(0.40, KNOB_OFF_RIGHT, PRESSED_OFF_RIGHT),
                                          spring(1.20, PRESSED_OFF_RIGHT, KNOB_OFF_RIGHT))}, knob),
    'ct-t-b-finger': (2.4, {'o': Prop(0, (0.34, 0.40, LINEAR, 0, 0.4), (1.30, 1.36, LINEAR, 0.4, 0)),
                            'x': Prop(0, (1.05, 1.30, LINEAR, 0, -60), (2.30, 2.40, LINEAR, -60, 0))}, finger_slide),
    'ct-t-c-knob': (3.6, {'L': left_edge(TOGGLE_START, spring(SWITCH, TOGGLE_START, KNOB_ON_LEFT),
                                         spring(BACK, KNOB_ON_LEFT, TOGGLE_START)),
                          'R': right_edge(KNOB_OFF_RIGHT, spring(SWITCH, KNOB_OFF_RIGHT, TOGGLE_END),
                                          spring(BACK, TOGGLE_END, KNOB_OFF_RIGHT))}, knob),
    'ct-t-d-off': (3, {'o': Prop(1, (0.75, 0.90, EASE_OUT, 1, 0), (2.25, 2.40, EASE_OUT, 0, 1))}, opacity),
    'ct-t-d-on': (3, {'o': Prop(0, (0.75, 0.90, EASE_OUT, 0, 1), (2.25, 2.40, EASE_OUT, 1, 0))}, opacity),
    'ct-t-d-track': (3, {'o': Prop(0, (0.75, 0.90, EASE_OUT, 0, 1), (2.25, 2.40, EASE_OUT, 1, 0))}, opacity),
}


def loop(name):
    return f'{name} {num(TOGGLE[name][0])}s linear infinite'


CSS += ''.join(emit(name, duration, props, render) for name, (duration, props, render) in TOGGLE.items())


NAV_EASE = bezier(0.32, 0.72, 0, 1, steps=16)
NAV_EASE_OUT = bezier(0, 0, 0.58, 1, steps=16)
NAV_TABS = ('home', 'servers', 'settings', 'profile')
NAV_ICONS = {'home': 'home', 'servers': 'hard_drive', 'settings': 'settings', 'profile': 'account_circle'}
NAV_TEXT = {'home': 'Home', 'servers': 'Servers', 'settings': 'Settings', 'profile': 'Profile'}
NAV_LABEL_WIDTH = {'home': 50.03125, 'servers': 53.171875, 'settings': 66.125, 'profile': 54.6875}
NAV_PAD, NAV_GAP, NAV_ICON_ITEM, NAV_BAR_H, NAV_CIRCLE = 8, 12, 48, 56, 40


def nav_active(tab):
    return NAV_ICON_ITEM + 8 + NAV_LABEL_WIDTH[tab]


EPSILON = 1e-7


def progress(curve, t, t0, t1):
    """Stop times are rounded to the microsecond, so a segment's last stop counts as its end."""
    return 0.0 if t <= t0 + EPSILON else 1.0 if t >= t1 - EPSILON else curve.progress((t - t0) / (t1 - t0))


def curve_times(curve, t0, t1):
    return [t0 + (t1 - t0) * i / curve.steps for i in range(curve.steps + 1)] + [t0 + (t1 - t0) * s for s in curve.extras]


def bar_width(widths):
    return 2 * NAV_PAD + NAV_GAP * (len(NAV_TABS) - 1) + sum(widths[tab] for tab in NAV_TABS)


def lefts(widths):
    out, x = {}, NAV_PAD
    for tab in NAV_TABS:
        out[tab] = x
        x += widths[tab] + NAV_GAP
    return out


class NavLoop:
    """A loop of taps (time, tab) from `start`: item widths, label opacities and the one indicator.

    The layout holds while the drop flows to a still target, then A's and B's widths change together
    as B opens, so the centred bar moves only by the difference of the two labels. The indicator runs
    its own phases on that live layout, its pills on the items' live boxes. Widths are the browser's:
    linear between their own keyframe stops, which the indicator's stops include, so the indicator
    and the items it sits on agree at every instant.
    """

    LAYOUT, CLOSE, LEAD, TRAIL, OPEN = (0.30, 0.60), (0.0, 0.15), (0.06, 0.30), (0.12, 0.36), (0.30, 0.80)
    LABEL_OUT, LABEL_IN = (0.0, 0.10), (0.32, 0.47)

    def __init__(self, duration, start, taps):
        self.duration, self.start = duration, start
        self.passes, current = [], start
        for t0, tab in taps:
            self.passes.append((t0, current, tab))
            current = tab
        self.width, self.label = {}, {}
        for tab in NAV_TABS:
            widths, labels = [], []
            for t0, src, dst in self.passes:
                if tab == src:
                    widths.append((t0 + self.LAYOUT[0], t0 + self.LAYOUT[1], NAV_EASE, nav_active(tab), NAV_ICON_ITEM))
                    labels.append((t0 + self.LABEL_OUT[0], t0 + self.LABEL_OUT[1], NAV_EASE_OUT, 1, 0))
                if tab == dst:
                    widths.append((t0 + self.LAYOUT[0], t0 + self.LAYOUT[1], NAV_EASE, NAV_ICON_ITEM, nav_active(tab)))
                    labels.append((t0 + self.LABEL_IN[0], t0 + self.LABEL_IN[1], NAV_EASE_OUT, 0, 1))
            on = tab == start
            self.width[tab] = Prop(nav_active(tab) if on else NAV_ICON_ITEM, *widths)
            self.label[tab] = Prop(1 if on else 0, *labels)
        self.stops = {tab: sorted({0.0, duration, *p.times()}) for tab, p in self.width.items()}

    def widths(self, t):
        out = {}
        for tab in NAV_TABS:
            stops, prop = self.stops[tab], self.width[tab]
            i = min(bisect.bisect_right(stops, t) - 1, len(stops) - 2)
            a, b = stops[i], stops[i + 1]
            out[tab] = prop.at(a) + (prop.at(b) - prop.at(a)) * (t - a) / (b - a)
        return out

    def indicator(self, t):
        """(L, R, H) in bar coordinates."""
        widths = self.widths(t)
        left = lefts(widths)
        started = [p for p in self.passes if p[0] <= t + EPSILON]
        if not started or t >= started[-1][0] + self.OPEN[1] - EPSILON:
            tab = started[-1][2] if started else self.start
            return left[tab], left[tab] + widths[tab], NAV_CIRCLE
        t0, src, dst = started[-1]
        x, y = left[src], left[dst]
        closed = progress(NAV_EASE, t, t0 + self.CLOSE[0], t0 + self.CLOSE[1])
        lead = progress(NAV_EASE, t, t0 + self.LEAD[0], t0 + self.LEAD[1])
        trail = progress(NAV_EASE, t, t0 + self.TRAIL[0], t0 + self.TRAIL[1])
        opened = progress(SPRING, t, t0 + self.OPEN[0], t0 + self.OPEN[1])
        rightward = NAV_TABS.index(dst) > NAV_TABS.index(src)
        right_share, left_share = (lead, trail) if rightward else (trail, lead)
        right = x + 44 + (widths[src] - 44) * (1 - closed) + (y - x) * right_share + (widths[dst] - 44) * opened
        left_edge = x + 4 - 4 * (1 - closed) + (y - x) * left_share - 4 * opened
        stretch = abs(y - x) * (lead - trail)
        return left_edge, right, NAV_CIRCLE - 8 * min(1.0, max(0.0, stretch) / 40)

    def times(self):
        out = [t for stops in self.stops.values() for t in stops]
        for t0, _, _ in self.passes:
            for curve, (a, b) in ((NAV_EASE, self.CLOSE), (NAV_EASE, self.LEAD), (NAV_EASE, self.TRAIL), (SPRING, self.OPEN)):
                out += curve_times(curve, t0 + a, t0 + b)
        return out

    def css(self, prefix):
        def box(t):
            left, right, height = self.indicator(t)
            return f'left:{num(left)}px;top:{num((NAV_BAR_H - height) / 2)}px;width:{num(right - left)}px;height:{num(height)}px'

        def copy(t):
            left, _, height = self.indicator(t)
            return f'left:{num(-left)}px;top:{num(-(NAV_BAR_H - height) / 2)}px'

        out = emit_at(f'{prefix}-ind', self.duration, self.times(), box) + emit_at(f'{prefix}-copy', self.duration, self.times(), copy)
        for tab in NAV_TABS:
            if self.width[tab].moves:
                out += emit(f'{prefix}-w-{tab}', self.duration, {'w': self.width[tab]}, lambda v: f"width:{num(v['w'])}px")
                out += emit(f'{prefix}-l-{tab}', self.duration, {'o': self.label[tab]}, opacity)
        return out


NAV_LOOP_S = 3.2
NAV_TAPS = {'a': ('servers', 'home'), 'b': ('settings', 'home')}
NAV_LOOPS = {tile: NavLoop(NAV_LOOP_S, 'home', [(0.4, there), (2.0, back)]) for tile, (there, back) in NAV_TAPS.items()}
NAV_REDUCED = 0.15
NAV_JUMP = 0.001


def nav_reduced_css(prefix, start, taps):
    out, current = '', start
    width = {tab: [] for tab in NAV_TABS}
    shown = {tab: [] for tab in NAV_TABS}
    for t0, tab in taps:
        width[current].append((t0, t0 + NAV_JUMP, LINEAR, nav_active(current), NAV_ICON_ITEM))
        width[tab].append((t0, t0 + NAV_JUMP, LINEAR, NAV_ICON_ITEM, nav_active(tab)))
        shown[current].append((t0, t0 + NAV_REDUCED, NAV_EASE_OUT, 1, 0))
        shown[tab].append((t0, t0 + NAV_REDUCED, NAV_EASE_OUT, 0, 1))
        current = tab
    for tab in NAV_TABS:
        if width[tab]:
            on = tab == start
            out += emit(f'{prefix}-w-{tab}', NAV_LOOP_S, {'w': Prop(nav_active(tab) if on else NAV_ICON_ITEM, *width[tab])},
                        lambda v: f"width:{num(v['w'])}px")
            out += emit(f'{prefix}-pill-{tab}', NAV_LOOP_S, {'o': Prop(1 if on else 0, *shown[tab])}, opacity)
    return out


def nav_loop(name):
    return f'{name} {num(NAV_LOOP_S)}s linear infinite'


CSS += ''.join(loop_.css(f'ct-n-{tile}') for tile, loop_ in NAV_LOOPS.items())
CSS += nav_reduced_css('ct-n-c', 'home', [(0.4, 'servers'), (2.0, 'home')])
