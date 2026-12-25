#version 440
// Verre liquide, dans l'esprit d'iOS 26 et de macOS Tahoe : des chiffres en verre épais qui
// courbent le fond d'écran à leurs bords, avec un peu d'irisation et des reflets de lumière.
//
// Recompiler après une modification (qt6-shadertools) :
//   /usr/lib/qt6/bin/qsb --glsl "100 es,120,150" --hlsl 50 --msl 12 -o verre-liquide.frag.qsb verre-liquide.frag

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 pas;          // taille d'un pixel, en coordonnées de texture
    float pente;       // rayon du relief, en pixels : règle l'arrondi des bords
    float refraction;  // déviation maximale au bord, en pixels
    float avecFond;    // 1 : le fond d'écran est derrière ; 0 : fond animé, verre seul
    vec4 teinteVerre;  // couleur du verre (blanc par défaut)
    vec2 lumiere;      // d'où vient la lumière (y vers le bas)
};

layout(binding = 1) uniform sampler2D fond;    // le fond d'écran derrière les chiffres, un peu flouté
layout(binding = 2) uniform sampler2D relief;  // la forme des chiffres, floutée : la hauteur du verre
layout(binding = 3) uniform sampler2D forme;   // la forme nette des chiffres

float hauteur(vec2 uv) { return texture(relief, uv).a; }

void main() {
    vec2 uv = qt_TexCoord0;
    float a = texture(forme, uv).a;
    if (a < 0.002) {
        fragColor = vec4(0.0);
        return;
    }

    // Pente du verre : la hauteur monte vers l'intérieur des chiffres
    vec2 d = pas * 2.0;
    vec2 g = vec2(hauteur(uv + vec2(d.x, 0.0)) - hauteur(uv - vec2(d.x, 0.0)),
                  hauteur(uv + vec2(0.0, d.y)) - hauteur(uv - vec2(0.0, d.y))) / 4.0;
    vec2 inclinaison = -g * pente;              // vers l'extérieur, plus forte près des bords
    float bord = clamp(length(inclinaison) * 1.6, 0.0, 1.0);
    float h = hauteur(uv);

    // Réfraction : près des bords, on voit le fond venu d'à côté, chaque couleur un peu décalée
    vec2 dev = inclinaison * refraction * pas;
    vec3 vu = vec3(texture(fond, uv + dev * 1.0).r,
                   texture(fond, uv + dev * 1.12).g,
                   texture(fond, uv + dev * 1.26).b);

    vec3 base = mix(teinteVerre.rgb * 0.62, vu, avecFond);
    // un verre épais éclaircit et blanchit légèrement ce qu'il y a derrière
    vec3 c = mix(base, teinteVerre.rgb, 0.17 + 0.1 * bord) * 1.05 + 0.04;

    // Lumière : un reflet franc sur les bords tournés vers elle, un plus doux en face (reflet interne)
    vec2 L = normalize(lumiere);
    float face = dot(inclinaison, L) * 1.7;
    float reflet = pow(clamp(face, 0.0, 1.0), 2.4);
    float interne = pow(clamp(-face, 0.0, 1.0), 2.6) * 0.3;
    // liseré : la frontière même du verre accroche la lumière
    float lisere = smoothstep(0.62, 0.5, h);
    c += teinteVerre.rgb * (reflet * 0.55 + interne + lisere * 0.3);

    // Sans fond d'écran à travers, le verre reste translucide et vit de ses reflets
    float opacite = mix(0.42, 1.0, avecFond);
    float alpha = a * clamp(opacite + reflet + lisere * 0.5, 0.0, 1.0);
    fragColor = vec4(min(c, vec3(1.0)) * alpha, alpha) * qt_Opacity;
}
