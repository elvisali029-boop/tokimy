#version 440
// Les styles lumineux du Visualiseur (voir WidgetVisualiseur.qml) : aurore, soie, lucioles, soleil, reliefs,
// et les simples, en traits très fins : fil, traits, perles, écho.
// Tous montent du bas de l'écran, symétriques, les graves au centre.
//
// Recompiler après une modification (qt6-shadertools) :
//   /usr/lib/qt6/bin/qsb --glsl "300 es,150" --hlsl 50 --msl 12 -o visualiseur.frag.qsb visualiseur.frag

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float style;    // 1 aurore, 2 soie, 3 lucioles, 4 soleil, 5 reliefs, 6 fil, 7 traits, 8 perles, 9 écho
    float temps;    // avance avec la musique
    float montee;   // 0 : rangé sous l'écran ; 1 : sorti
    float basse;    // force des graves, 0 à 1
    vec2 taille;    // en pixels
    vec4 c1;
    vec4 c2;
    vec4 c3;
    mat4 vif0;      // 32 niveaux, du centre vers le bord
    mat4 vif1;
    mat4 lent0;     // les mêmes, qui suivent en retard
    mat4 lent1;
};

const float PI = 3.14159265;

float hasard(vec2 p) {
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}
float bruit(float x, float graine) {
    float i = floor(x), f = fract(x);
    return mix(hasard(vec2(i, graine)), hasard(vec2(i + 1.0, graine)), f * f * (3.0 - 2.0 * f));
}
float lire(int i, float retard) {
    int k = min(abs(i), 31), j = k % 16;
    float v = k < 16 ? vif0[j % 4][j / 4] : vif1[j % 4][j / 4];
    float l = k < 16 ? lent0[j % 4][j / 4] : lent1[j % 4][j / 4];
    return mix(v, l, retard);
}
// Niveau à la place x (0 au centre, 1 au bord), adouci entre deux notes
float niveau(float x, float retard) {
    float p = clamp(abs(x), 0.0, 1.0) * 31.0, f = fract(p);
    int i = int(floor(p));
    float a = lire(i - 1, retard), b = lire(i, retard), c = lire(i + 1, retard), d = lire(i + 2, retard);
    // B-spline : une courbe sans angle
    float f2 = f * f, f3 = f2 * f;
    return (a * (1.0 - 3.0 * f + 3.0 * f2 - f3) + b * (4.0 - 6.0 * f2 + 3.0 * f3)
          + c * (1.0 + 3.0 * f + 3.0 * f2 - 3.0 * f3) + d * f3) / 6.0;
}
vec3 degrade(float t) {
    t = clamp(t, 0.0, 1.0);
    return t < 0.5 ? mix(c1.rgb, c2.rgb, t * 2.0) : mix(c2.rgb, c3.rgb, t * 2.0 - 1.0);
}
// Pose une couleur par-dessus ce qui est déjà dessiné (alpha prémultiplié)
void poser(inout vec4 s, vec3 c, float a) {
    a = clamp(a, 0.0, 1.0);
    s = vec4(c * a, a) + s * (1.0 - a);
}

// Des rideaux de lumière qui ondulent, plus hauts là où la musique est forte
vec4 aurore(float x, float h) {
    vec4 s = vec4(0.0);
    for (int k = 2; k >= 0; k--) {
        float fk = float(k);
        float pli = 0.045 * sin(h * 3.2 + temps * (0.5 + 0.13 * fk) + fk * 2.1) + 0.02 * sin(h * 7.0 - temps * 0.8 + fk);
        float cx = x + pli + 0.03 * fk * sin(temps * 0.21 + fk);
        float n = niveau(cx, 0.35 + 0.3 * fk);
        float haut = (0.32 + 1.05 * n) * (0.78 + 0.22 * bruit(cx * 9.0 + temps * 0.3, fk + 3.0));
        float rayons = 0.5 + 0.5 * bruit(cx * 46.0 + temps * 0.7 * (fk - 1.0), fk + 9.0);
        rayons *= 0.72 + 0.28 * bruit(cx * 130.0 - temps * 0.9, fk + 17.0);
        float t = h / max(haut, 0.01);
        float a = pow(clamp(1.0 - t, 0.0, 1.0), 1.15) * rayons * (0.5 + 0.6 * n);
        poser(s, degrade(t * 0.75 + 0.14 * fk), a * (0.95 - 0.18 * fk));
    }
    return s;
}

// Un voile de fils fins qui se croisent, avec un léger reflet entre eux
vec4 soie(float x, float h) {
    vec4 s = vec4(0.0);
    float px = 1.0 / taille.y;
    const int N = 16;
    for (int i = 0; i < N; i++) {
        float f = float(i) / float(N - 1);
        float n = niveau(x * (0.86 + 0.14 * f), f * 0.9);
        float onde = 0.05 * sin(x * 5.0 + temps * 0.9 + f * 3.4) + 0.03 * sin(x * 11.0 - temps * 0.7 + f * 6.0);
        float y = 0.05 + n * (0.12 + 0.78 * f) + onde * (0.35 + n);
        float pente = dFdx(y) * taille.y;
        float d = abs(h - y) / sqrt(1.0 + pente * pente);
        float trait = smoothstep(1.7 * px, 0.4 * px, d) * (0.42 + 0.4 * f);
        float halo = exp(-d * 60.0) * 0.07;
        vec3 c = degrade(0.75 * f + 0.25 * abs(x));
        poser(s, c, h < y ? 0.028 : 0.0);
        poser(s, c, trait + halo);
    }
    return s;
}

// Des étincelles qui s'élèvent d'une braise, plus nombreuses et plus hautes sur les notes fortes
vec4 lucioles(float x, float h) {
    vec4 s = vec4(0.0);
    float large = taille.x / taille.y * 0.5;
    float n0 = niveau(x, 0.8);
    poser(s, degrade(h * 2.0), 0.5 * exp(-h / (0.05 + 0.2 * n0)));
    for (int k = 0; k < 4; k++) {
        float fk = float(k), maille = 0.085 + 0.045 * fk;
        vec2 p = vec2(x * large, h) / maille;
        float col = floor(p.x);
        p.y -= temps * (0.55 + 0.7 * hasard(vec2(col, fk + 5.0))) * (1.25 - 0.18 * fk);
        vec2 id = vec2(col, floor(p.y));
        float r1 = hasard(id + fk * 17.0), r2 = hasard(id.yx + fk * 31.0 + 2.0), r3 = hasard(id + 71.0 + fk);
        vec2 c = vec2(0.5 + 0.28 * sin(temps * (0.4 + r1) + r2 * 6.28), 0.3 + 0.4 * r2);
        float d = length(fract(p) - c) * maille * taille.y;      // en pixels
        float n = niveau((col + 0.5) * maille / large, 0.5);
        float haut = 0.3 + 1.1 * n;
        float vie = smoothstep(haut, haut * 0.35, h) * step(r3, 0.5 + 0.5 * n);
        float eclat = 0.6 + 0.4 * sin(temps * (2.0 + 3.0 * r1) + r2 * 6.28);
        float rayon = (1.5 + 2.4 * r1 + 0.9 * fk) * taille.y / 460.0;
        float a = smoothstep(rayon + 0.8, rayon - 0.8, d) * 0.95 + 0.5 * exp(-d / (rayon * 2.6));
        // le halo s'éteint en rond avant le bord de sa case : pas de carré visible
        a *= smoothstep(0.22, 0.07, length(fract(p) - c));
        poser(s, mix(degrade(r2), c1.rgb, 0.2), a * vie * eclat);
    }
    return s;
}

// Un astre qui se lève au milieu du bord bas, avec une couronne qui suit la musique
vec4 soleil(float x, float h) {
    vec4 s = vec4(0.0);
    vec2 p = vec2(x * taille.x / taille.y * 0.5, h + 0.1);
    float r = length(p), angle = atan(abs(p.x), p.y) / (PI * 0.5);
    float R = 0.46 + 0.045 * basse;
    float n = niveau(angle * 0.95, 0.1), doux = niveau(angle * 0.95, 0.9);
    float px = 1.0 / taille.y;
    float dehors = r - R;
    // lueur au ras du sol, sur toute la largeur
    poser(s, c3.rgb, 0.42 * exp(-h / (0.035 + 0.12 * niveau(x, 0.8))) * (1.0 - 0.5 * abs(x)));
    if (dehors > 0.0) {
        float a = exp(-dehors / (0.05 + 0.16 * doux)) * 0.5;
        float fin = bruit(angle * 70.0, 4.0) * 0.6 + bruit(angle * 170.0 + temps * 0.4, 8.0) * 0.4;
        float portee = 0.05 + 0.6 * n * (0.5 + 0.5 * fin);
        float rayon = pow(clamp(1.0 - dehors / portee, 0.0, 1.0), 1.3) * (0.3 + 0.7 * fin);
        poser(s, degrade(dehors * 2.0), a);
        poser(s, degrade(0.15 + dehors * 1.6), rayon * 0.8);
    } else {
        // disque translucide, plus dense vers le bord
        float bord = r / R;
        poser(s, degrade(1.0 - h * 1.6), 0.2 + 0.4 * pow(bord, 5.0));
    }
    poser(s, mix(c1.rgb, vec3(1.0), 0.35), smoothstep(2.6 * px, 0.6 * px, abs(dehors)) * 0.9);
    return s;
}

// Des lignes de crête l'une derrière l'autre, comme un paysage qui s'éloigne
vec4 reliefs(float x, float h) {
    vec4 s = vec4(0.0);
    float px = 1.0 / taille.y;
    const int N = 13;
    for (int i = N - 1; i >= 0; i--) {                // du fond vers l'avant : chaque crête cache un peu les suivantes
        float f = float(i) / float(N - 1);
        float cx = x * (1.0 + 0.25 * f);
        float grain = bruit(cx * 11.0 + float(i) * 5.7 + temps * 0.25, float(i)) * 0.62
                    + bruit(cx * 27.0 - float(i) * 3.1 - temps * 0.2, float(i) + 40.0) * 0.38;
        float n = niveau(cx + 0.05 * sin(float(i) * 2.4), 0.15 + 0.8 * f);
        float forme = exp(-cx * cx * 3.2) * 0.86 + 0.14;
        float y = 0.02 + 0.4 * f + n * grain * forme * 0.78;
        float pente = dFdx(y) * taille.y;
        float d = abs(h - y) / sqrt(1.0 + pente * pente);
        vec3 c = degrade(f);
        // sous la crête : on efface en partie ce qui est derrière, puis un voile de couleur
        float dessous = smoothstep(-px, px, y - h);
        s *= 1.0 - 0.72 * dessous;
        float loin = 1.0 - 0.5 * f, cote = smoothstep(0.92, 0.3, abs(x) + 0.12 * f);
        poser(s, c, dessous * 0.2 * cote * exp(-(y - h) * 5.0));
        poser(s, c, smoothstep(1.8 * px, 0.5 * px, d) * loin * cote);
    }
    return s;
}

// Les styles simples : un trait garde la même finesse sur tous les écrans, et s'efface vers les côtés
float fin(float d, float large) { return smoothstep(large * 0.5 + 0.6, large * 0.5 - 0.4, d); } // d en pixels
float cotes(float x) { return smoothstep(1.0, 0.6, abs(x)); }
// Un trait fin a besoin de plus de contraste : plus clair si la teinte est claire, plus foncé sinon
vec3 net(vec3 c) { return dot(c, vec3(0.3, 0.6, 0.1)) > 0.42 ? mix(c, vec3(1.0), 0.32) : c * 0.82; }
float ech() { return max(1.0, taille.y / 680.0); }
// Des traits longs même sur les notes moyennes
float allonger(float n) { return pow(clamp(n, 0.0, 1.0), 0.75); }

// Une seule ligne, qui respire avec la musique, et son écho très pâle
vec4 fil(float x, float h) {
    vec4 s = vec4(0.0);
    for (int k = 1; k >= 0; k--) {
        float fk = float(k);
        float y = 0.05 + 0.76 * allonger(niveau(x, fk)) * mix(1.0, 0.8, x * x) + 0.012 * sin(x * 9.0 + temps * 1.3 + fk);
        float pente = dFdx(y) * taille.y;
        float d = abs(h - y) * taille.y / sqrt(1.0 + pente * pente);
        vec3 c = degrade(abs(x) * 0.9 + 0.1 * fk);
        float force = (1.0 - 0.65 * fk) * cotes(x);
        // sur une pente raide, la lueur ne doit pas filer vers le haut et le bas
        poser(s, c, 0.2 * exp(-max(d, abs(h - y) * taille.y * 0.4) / (7.0 * ech())) * force);
        poser(s, net(c), fin(d, 1.5 * ech()) * force);
    }
    return s;
}

// Des cheveux de lumière, serrés, nets en haut et fondus vers le bas
vec4 traits(float x, float h) {
    vec4 s = vec4(0.0);
    float pas = 9.0 * ech(), px = x * taille.x * 0.5, i = floor(px / pas + 0.5);
    float cx = i * pas / (taille.x * 0.5);
    float n = allonger(niveau(cx, 0.15)) * (0.72 + 0.28 * bruit(abs(i) * 0.9 + temps * 1.6, 2.0));
    float haut = 0.03 + 0.85 * n, t = clamp(h / haut, 0.0, 1.0);
    float d = abs(px - i * pas);
    vec3 c = degrade(0.7 * abs(cx) + 0.3 * h);
    float corps = smoothstep(haut + 0.004, haut - 0.004, h) * (0.1 + 0.85 * t * t);
    poser(s, c, exp(-d / (2.2 * ech())) * 0.25 * corps * cotes(cx));
    poser(s, net(c), fin(d, 1.4 * ech()) * corps * cotes(cx));
    return s;
}

// Des tiges presque invisibles, chacune avec une perle qui monte et redescend
vec4 perles(float x, float h) {
    vec4 s = vec4(0.0);
    float pas = 18.0 * ech(), px = x * taille.x * 0.5, i = floor(px / pas + 0.5);
    float cx = i * pas / (taille.x * 0.5);
    float vie = 0.8 + 0.2 * bruit(abs(i) * 0.8 + temps * 1.1, 5.0);
    float y = 0.03 + 0.82 * allonger(niveau(cx, 0.45)) * vie;
    float dx = abs(px - i * pas), dy = (h - y) * taille.y, d = length(vec2(dx, dy));
    vec3 c = degrade(0.8 * abs(cx) + 0.2 * y);
    float force = cotes(cx);
    poser(s, net(c), fin(dx, 1.0 * ech()) * step(h, y) * 0.5 * pow(clamp(h / y, 0.0, 1.0), 1.6) * force);
    poser(s, c, 0.4 * exp(-d / (3.6 * ech())) * smoothstep(pas * 0.5, pas * 0.25, d) * force);
    poser(s, net(c), smoothstep(2.3 * ech() + 0.6, 2.3 * ech() - 0.6, d) * force);
    return s;
}

// Une ligne d'horizon, et la musique en petits traits de part et d'autre, comme un enregistrement
vec4 echo(float x, float h) {
    vec4 s = vec4(0.0);
    float pas = 6.0 * ech(), px = x * taille.x * 0.5, i = floor(px / pas + 0.5);
    float cx = i * pas / (taille.x * 0.5), axe = 0.32;
    float n = allonger(niveau(cx, 0.1)) * (0.45 + 0.55 * bruit(abs(i) * 1.7 + temps * 2.0, 7.0));
    float moitie = 0.006 + 0.32 * n, dh = abs(h - axe), t = dh / moitie;
    vec3 c = degrade(abs(cx));
    // le bas est plus pâle, comme un reflet
    float force = cotes(cx) * (h < axe ? 0.5 : 0.95);
    poser(s, c, fin(dh * taille.y, 1.0) * 0.45 * cotes(x));
    poser(s, net(c), fin(abs(px - i * pas), 1.4 * ech()) * smoothstep(1.0, 0.7, t) * (1.0 - 0.35 * t) * force);
    poser(s, c, 0.14 * exp(-dh / (0.02 + 0.1 * niveau(x, 0.5))) * cotes(x));
    return s;
}

void main() {
    float x = qt_TexCoord0.x * 2.0 - 1.0;                    // -1 à 1
    float h = 1.0 - qt_TexCoord0.y + (1.0 - montee) * 1.05;  // 0 en bas ; glisse sous l'écran quand il se range
    vec4 s = style < 1.5 ? aurore(x, h) : style < 2.5 ? soie(x, h) : style < 3.5 ? lucioles(x, h)
           : style < 4.5 ? soleil(x, h) : style < 5.5 ? reliefs(x, h) : style < 6.5 ? fil(x, h)
           : style < 7.5 ? traits(x, h) : style < 8.5 ? perles(x, h) : echo(x, h);
    s *= smoothstep(0.0, 0.12, qt_TexCoord0.y);              // jamais coupé net en haut
    s *= 1.0 + (hasard(gl_FragCoord.xy * 0.01) - 0.5) * 0.03; // un grain invisible : pas de paliers dans les dégradés
    fragColor = s * qt_Opacity;
}
