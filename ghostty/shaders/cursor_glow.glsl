// cursor_glow.glsl
// cmux（Ghostty）を、ゲーミング PC のように光らせるシェーダー。
//
// - 選んでいるペインの縁：虹色の光が流れる帯（ゲーミング PC の LED の帯のように）
// - カーソル：縁が蛍光緑に光り、まわりに光がにじむ。明るさはゆっくり変わる
// - カーソルが動いたとき：元の位置から新しい位置へ伸び、あとを引きながら縮む（Neovide の動くカーソルのような動き）。
//   伸びた部分も光り、動いた直後はさらに強く光る
// - RAINBOW を 1 にすると、カーソルの光も蛍光緑の代わりに虹色が回る
// - プログラムがカーソルを隠しているとき（Claude Code など）は、カーソルは光らせない（縁の帯は出す）
//
// あとを引く動きは、sahaj-b/ghostty-cursor-shaders の cursor_warp.glsl を元にしている。
// https://github.com/sahaj-b/ghostty-cursor-shaders
// Copyright (c) 2026 Sahaj Bhatt, MIT License（全文はファイルの最後）
//
// 使い方（ghostty/config）：
//   custom-shader = ~/.config/cmux/ghostty/shaders/cursor_glow.glsl
//   custom-shader-animation = true

// ---- 選んでいるペインの縁の帯 ----
// 長さは画面の画素（Retina では 2 画素が 1pt）。
const float BORDER               = 1.0;  // 1 で縁に帯を出す、0 で出さない
const float BORDER_WIDTH         = 3.0;  // 帯の太さ
const float BORDER_STRENGTH      = 0.9;  // 帯の明るさ
const float BORDER_GLOW          = 24.0; // 帯から内側ににじむ光の幅
const float BORDER_GLOW_STRENGTH = 0.2;  // 内側ににじむ光の強さ
const float BORDER_SPEED         = 0.15; // 色が流れる速さ（1 秒に何周するか）
const float BORDER_COLORS        = 2.0;  // 縁 1 周に、虹を何周ぶん並べるか

// ---- カーソルの光 ----
// 長さは、カーソルの高さを 1 とした割合。
const vec3  GLOW_COLOR     = vec3(0.22, 1.0, 0.08); // 光の色（蛍光緑）。RGB を 0〜1 で書く
const float RAINBOW        = 0.0;  // 1 で虹色が回る、0 で GLOW_COLOR
const float RAINBOW_SPEED  = 0.35; // 虹色が回る速さ（1 秒に何周するか）
const float RIM_SIZE       = 0.08; // 縁の強い光の幅
const float RIM_STRENGTH   = 0.7;  // 縁の強い光の強さ
const float GLOW_SIZE      = 0.6;  // まわりににじむ光の広がり
const float GLOW_STRENGTH  = 0.45; // まわりににじむ光の強さ
const float PULSE_SPEED    = 2.0;  // 明るさが変わる速さ
const float PULSE_DEPTH    = 0.3;  // 明るさが変わる幅（0 で変わらない）
const float FLASH_STRENGTH = 0.6;  // 動いた直後に足す光の強さ
const float FLASH_DURATION = 0.4;  // 動いた直後の光が消えるまでの秒数
const float UNFOCUSED_DIM  = 0.35; // 選んでいないペインの光の強さ（倍率）

// ---- カーソルがあとを引く動き ----
const float SMEAR_DURATION = 0.2;  // 伸びたカーソルが縮みきるまでの秒数
const float SMEAR_LENGTH   = 0.8;  // 0 で伸びない（角がそろって動く）、1 で最も長く伸びる
const float SMEAR_MIN_JUMP = 1.5;  // これより短い移動（1 文字打つなど）では伸ばさない
const float SMEAR_GLOW     = 0.5;  // 伸びた部分のまわりの光の強さ

const float TAU = 6.28318530718;

// 点 p から矩形の縁までの距離。矩形の中では負になる。
float sdBox(vec2 p, vec2 center, vec2 halfSize) {
    vec2 d = abs(p - center) - halfSize;
    return length(max(d, 0.0)) + min(max(d.x, d.y), 0.0);
}

// sdQuad の辺 1 本ぶん。点 p から辺 a→b までの距離の 2 乗の最小を返し、p が中にあるかを sign に積む。
// Inigo Quilez の 2D 距離関数を元にした cursor_warp.glsl の実装を、名前だけ変えて使う。
float quadEdge(vec2 p, vec2 a, vec2 b, inout float sign, float squaredDistance) {
    vec2 edge = b - a;
    vec2 fromA = p - a;
    vec2 nearest = a + edge * clamp(dot(fromA, edge) / dot(edge, edge), 0.0, 1.0);
    squaredDistance = min(squaredDistance, dot(p - nearest, p - nearest));

    float above = step(0.0, p.y - a.y);
    float below = 1.0 - step(0.0, p.y - b.y);
    float leftSide = 1.0 - step(0.0, edge.x * fromA.y - edge.y * fromA.x);
    float all = above * below * leftSide;
    float none = (1.0 - above) * (1.0 - below) * (1.0 - leftSide);
    sign *= mix(1.0, -1.0, step(0.5, all + none));
    return squaredDistance;
}

// 点 p から四角形 v1→v2→v3→v4 の縁までの距離。四角形の中では負になる。
float sdQuad(vec2 p, vec2 v1, vec2 v2, vec2 v3, vec2 v4) {
    float sign = 1.0;
    float squaredDistance = dot(p - v1, p - v1);
    squaredDistance = quadEdge(p, v1, v2, sign, squaredDistance);
    squaredDistance = quadEdge(p, v2, v3, sign, squaredDistance);
    squaredDistance = quadEdge(p, v3, v4, sign, squaredDistance);
    squaredDistance = quadEdge(p, v4, v1, sign, squaredDistance);
    return sign * sqrt(squaredDistance);
}

// カーソルの矩形の中心。x, y は +Y 側の角、z, w は幅と高さ。
vec2 cursorCenter(vec4 cursor) {
    return vec2(cursor.x + cursor.z * 0.5, cursor.y - cursor.w * 0.5);
}

// 長さの単位。細いバーや低い下線のカーソルでも、だいたい文字の高さになるようにする。
float cursorUnit(vec4 cursor) {
    return max(max(cursor.w, cursor.z * 2.0), 1.0);
}

// 角が、動く向きの前・横・後ろのどこにあるかで、新しい位置に着くまでの時間を決める。
// 前の角はすぐ着き、後ろの角は遅れて着くので、そのあいだカーソルが伸びる。
float cornerDuration(vec2 corner, vec2 moveSign) {
    float alignment = dot(corner, moveSign);
    float leadDuration = SMEAR_DURATION * (1.0 - SMEAR_LENGTH);
    float sideDuration = (leadDuration + SMEAR_DURATION) * 0.5;
    return alignment > 0.5 ? leadDuration : (alignment > -0.5 ? sideDuration : SMEAR_DURATION);
}

// 角がどこまで進んだか（0 で元の位置、1 で新しい位置）。初めは速く、着く前にゆっくりになる。
float cornerProgress(float sinceMove, float duration) {
    float x = clamp(sinceMove / max(duration, 1e-4), 0.0, 1.0);
    return sqrt(1.0 - (x - 1.0) * (x - 1.0));
}

// 色相（0〜1 で 1 周）から、彩度の高い虹色を作る。
vec3 rainbow(float hue) {
    return clamp(abs(mod(hue * 6.0 + vec3(0.0, 4.0, 2.0), 6.0) - 3.0) - 1.0, 0.0, 1.0);
}

// 光の色。強いところほど白に近づけて、ネオン管のような芯にする。
vec3 neon(vec3 color, float intensity) {
    float hot = clamp(intensity - 1.0, 0.0, 1.0);
    return mix(color * intensity, vec3(1.0), hot * 0.6);
}

// スクリーン合成。明るくするだけで、下の文字は消さない。
vec3 screenBlend(vec3 base, vec3 light) {
    return 1.0 - (1.0 - base) * (1.0 - light);
}

// ペインの縁の帯。色はペインの中心のまわりを回るように流れる。
vec3 borderLight(vec2 p) {
    vec2 size = iResolution.xy;
    float edgeDistance = min(min(p.x, p.y), min(size.x - p.x, size.y - p.y));
    // 縦横の比をそろえて、どの辺でも色が同じくらいの速さで流れるようにする。
    vec2 fromCenter = (p - size * 0.5) / size;
    float angle = length(fromCenter) < 1e-6 ? 0.0 : atan(fromCenter.y, fromCenter.x) / TAU;
    vec3 color = rainbow(angle * BORDER_COLORS - iTime * BORDER_SPEED);
    float band = 1.0 - smoothstep(BORDER_WIDTH - 0.5, BORDER_WIDTH + 0.5, edgeDistance);
    float glow = exp(-edgeDistance / BORDER_GLOW);
    return color * (BORDER_STRENGTH * band + BORDER_GLOW_STRENGTH * glow);
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec4 base = texture(iChannel0, fragCoord / iResolution.xy);
    vec3 light = vec3(0.0);
    float smearFill = 0.0;
    vec3 smearFillColor = vec3(0.0);

    // 選んでいるペインの縁の帯。カーソルが隠れていても出す。
    if (iFocus == 1) {
        light += borderLight(fragCoord) * BORDER;
    }

    bool hasCursor = iCurrentCursor.z > 0.0 || iCurrentCursor.w > 0.0;
    if (iCursorVisible == 1 && hasCursor) {
        vec4 current = iCurrentCursor;
        vec4 previous = iPreviousCursor;
        float unit = cursorUnit(current);
        vec2 center = cursorCenter(current);
        float sinceMove = iTime - iTimeCursorChange;
        float focus = iFocus == 1 ? 1.0 : UNFOCUSED_DIM;
        float timeHue = iTime * RAINBOW_SPEED;
        vec3 cursorLight = vec3(0.0);

        // カーソルのまわりの光。縁の強い光と、まわりににじむ光を重ねる。
        // カーソルの上には重ねず、外側だけを光らせる。
        vec2 direction = fragCoord - center;
        float angle = length(direction) < 1e-3 ? 0.0 : atan(direction.y, direction.x);
        vec3 haloColor = mix(GLOW_COLOR, rainbow(timeHue + angle / TAU), RAINBOW);

        float edgeDistance = sdBox(fragCoord, center, current.zw * 0.5);
        float insideCursor = step(edgeDistance, 0.0);
        float outside = smoothstep(0.0, 1.5, edgeDistance);
        float distanceOutside = max(edgeDistance, 0.0);
        float rim = exp(-distanceOutside / (unit * RIM_SIZE));
        float bloom = exp(-distanceOutside / (unit * GLOW_SIZE));

        float pulse = 1.0 - PULSE_DEPTH * (0.5 + 0.5 * sin(iTime * PULSE_SPEED));
        float flash = FLASH_STRENGTH * (1.0 - smoothstep(0.0, FLASH_DURATION, sinceMove));
        float intensity = (RIM_STRENGTH * rim + GLOW_STRENGTH * bloom) * pulse + flash * bloom;
        cursorLight += neon(haloColor, intensity) * outside;

        // カーソルが動いたとき、元の位置から新しい位置へ伸び、あとを引きながら縮む。
        bool hasPrevious = previous.z > 0.0 || previous.w > 0.0;
        vec2 move = center - cursorCenter(previous);
        if (hasPrevious && sinceMove < SMEAR_DURATION && length(move) > unit * SMEAR_MIN_JUMP) {
            vec2 moveSign = sign(move);
            float durationTopLeft = cornerDuration(vec2(-1.0, 1.0), moveSign);
            float durationTopRight = cornerDuration(vec2(1.0, 1.0), moveSign);
            float durationBottomLeft = cornerDuration(vec2(-1.0, -1.0), moveSign);
            float durationBottomRight = cornerDuration(vec2(1.0, -1.0), moveSign);
            // 左右に動くときは、前の縦の辺の 2 つの角を同じ時間にして、辺をまっすぐに保つ。
            if (moveSign.x > 0.5) {
                durationTopRight = cornerDuration(vec2(1.0, 0.0), moveSign);
                durationBottomRight = durationTopRight;
            }
            if (moveSign.x < -0.5) {
                durationTopLeft = cornerDuration(vec2(-1.0, 0.0), moveSign);
                durationBottomLeft = durationTopLeft;
            }

            // 「上」は +Y 側。画面の上下の向きによらず、同じ計算で動く。
            vec2 topLeft = mix(previous.xy, current.xy,
                cornerProgress(sinceMove, durationTopLeft));
            vec2 topRight = mix(previous.xy + vec2(previous.z, 0.0), current.xy + vec2(current.z, 0.0),
                cornerProgress(sinceMove, durationTopRight));
            vec2 bottomRight = mix(previous.xy + vec2(previous.z, -previous.w), current.xy + vec2(current.z, -current.w),
                cornerProgress(sinceMove, durationBottomRight));
            vec2 bottomLeft = mix(previous.xy + vec2(0.0, -previous.w), current.xy + vec2(0.0, -current.w),
                cornerProgress(sinceMove, durationBottomLeft));
            float smearDistance = sdQuad(fragCoord, topLeft, topRight, bottomRight, bottomLeft);

            // 伸びた部分は、カーソルと同じ色で塗る。色はカーソルの角の内側から取る。
            // カーソルが点滅で消えていて色を取れないときは、光の色で塗る。
            vec4 cursorPixel = texture(iChannel0, (current.xy + vec2(1.0, -1.0)) / iResolution.xy);
            smearFillColor = cursorPixel.a > 0.5 ? cursorPixel.rgb : GLOW_COLOR;
            smearFill = (1.0 - smoothstep(-0.5, 0.5, smearDistance)) * (1.0 - insideCursor);

            // 伸びた部分のまわりも光らせ、縮むにつれて弱める。
            float fade = 1.0 - sinceMove / SMEAR_DURATION;
            float smearBloom = exp(-max(smearDistance, 0.0) / (unit * GLOW_SIZE * 0.5));
            vec3 smearColor = mix(GLOW_COLOR, rainbow(timeHue), RAINBOW);
            cursorLight += neon(smearColor, SMEAR_GLOW * smearBloom * fade) * (1.0 - smearFill) * (1.0 - insideCursor);
        }

        light += cursorLight * focus;
    }

    // cmux は端末の背景を透明（alpha 0）で描くので、alpha も光の明るさまで上げないと光が見えない。
    // 色は alpha をかけ済み（premultiplied）として扱う。
    light = clamp(light, 0.0, 1.0);
    float lightAlpha = max(max(light.r, light.g), light.b);
    vec4 glowed = vec4(screenBlend(base.rgb, light), max(base.a, lightAlpha));
    fragColor = mix(glowed, vec4(smearFillColor, 1.0), smearFill);
}

// MIT License
//
// Copyright (c) 2026 Sahaj Bhatt
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in all
// copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
// SOFTWARE.
