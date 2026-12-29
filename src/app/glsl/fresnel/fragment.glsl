

// precision mediump float;

varying vec2 vUv;
varying float vProgress;
varying vec3 vSphereNormal; // 法線の情報
varying vec3 vViewDirection;

uniform float uTick;
uniform sampler2D tex1;
uniform float uHover;
uniform vec4 uResolution;
uniform float uReversal;

#pragma glslify: coverUv = require(../shader-util/coverUv) // object-fit
#pragma glslify: grayscale = require(../shader-util/grayscale) // テクスチャをグレーに


void main() {
  vec2 coveredUv = coverUv(vUv, uResolution);
  vec4 tex = texture(tex1, coveredUv);
  // vec4 tex = texture(tex1, vUv); // 
  vec4 gray = grayscale(tex); // テクスチャをグレーに
  vec4 planeColor = mix(gray, tex, uHover); // ホバー時に本来の色に

  // fragmentに線形補間でわたってきても正規化されていないものもあるので、ここでも正規化
  vec3 N = normalize(vSphereNormal); // 法線。normalizedで正規化(ベクトルの長さを1に)
  vec3 V = normalize(vViewDirection); // 球からカメラへの方向ベクトル

  // 内積
  // NもVも正規化されているので、内積は-1 〜 1の範囲になる。
  // maxでマイナスを丸めて、0 〜 1の範囲で扱う
  float NdotV = max(dot(N, V), 0.0); 

  // 内積を反転させて、乗倍
  // 端がより白くなり、内側が黒くなる。指数関数的に数値がおおきくなるため。
  float fresnel = pow(1.0 - NdotV, 2.0); 

  vec3 sphereRGB = vec3(fresnel);


  // 法線に数値をかけあわせる ... 時間とともにむきが変わるベクトル
  // x ... -0.3 〜 0.3
  // y ... -0.3 〜 0.3
  // z ... 1。全てZ方向
  // vec3 ray = vec3(0., 0., 1.);
  // vec3 ray = vec3(cos(uTick * 0.01) * .3, sin(uTick * .01) * .3 , 1.);

  // rayとvSphereNormalを掛け合わせる(内積をとる)
  // dot()...内積。ここでは3次元の内積の値。
  //         同じ方向 → 大きな値。直角 → 0。反対方向 → マイナス
  // ray ... 時間とともに向きが変わるベクトル
  // vSphereNormal ... 球体表面の各頂点が向いている方向
  // 大体、-0.6 〜 0.6
  // float fresnel = dot(ray, vSphereNormal) * .5;

  // sphereの色を決める。
  // uReversalで色を反転
  // vec3 sphereRGB = mix(vec3(fresnel), 1. - vec3(fresnel), uReversal);
  // vec4 sphereColor = vec4(sphereRGB, .7);

  // vec4 color = mix(sphereColor, planeColor, vProgress);
  
  // gl_FragColor = color;
  gl_FragColor = vec4(sphereRGB, 1.0);
}
