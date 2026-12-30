
// fresnel-glass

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
uniform float uFresnelExponent;

#pragma glslify: coverUv = require(../shader-util/coverUv) // object-fit
#pragma glslify: grayscale = require(../shader-util/grayscale) // テクスチャをグレーに

#pragma glslify: noise2 = require(glsl-noise/simplex/2d);
#pragma glslify: noise3 = require(glsl-noise/simplex/3d);


void main() {
  vec2 coveredUv = coverUv(vUv, uResolution);
  vec4 tex = texture(tex1, coveredUv);
  // vec4 tex = texture(tex1, vUv); // 
  vec4 gray = grayscale(tex); // テクスチャをグレーに
  vec4 planeColor = mix(gray, tex, uHover); // ホバー時に本来の色に

  // fragmentに線形補間でわたってきても正規化されていないものもあるので、ここでも正規化
  vec3 N = normalize(vSphereNormal); // 法線。
  vec3 V = normalize(vViewDirection); // 球からカメラへの方向ベクトル

  // 内積
  // 法線とカメラの向きがあっている頂点ほど1に近くなる
  // NもVも正規化されているので、内積は-1 〜 1の範囲になる。
  // maxでマイナスを丸めて、0 〜 1の範囲で扱う
  float NdotV = max(dot(N, V), 0.0); 

  // 内積を反転させて、乗倍
  // 端がより白くなり、内側が黒くなる。指数関数的に数値がおおきくなるため。
  // float fresnel = pow(1.0 - NdotV, uFresnelExponent); 
  float fresnel1 = pow(1.0 - NdotV, uFresnelExponent); // 広く柔らかい光
  float fresnel2 = pow(1.0 - NdotV, uFresnelExponent * 2.5); // 輪郭に集中する鋭い光

  float fresnel = (fresnel1 * 0.6) + (fresnel2 * 0.4); // 光を合成

  // 色をつける。ガラスの色
  vec3 innerColor = vec3(0.015, 0.025, 0.045);
  vec3 rimColor = vec3(0.35, 0.75, 1.0);

  vec3 sphereRGB = mix(innerColor, rimColor, fresnel);

  sphereRGB += vec3(0.8, 0.95, 1.0) * fresnel2 * 0.3;

  float alpha = mix(0.08, 0.55, fresnel); // 透明度

  // ノイズをプラス
  // float noise = noise3(vec3(vUv * 100.0 - uTick*0.01, uTick * 0.001));
  // fresnel += noise * 0.2;

  // vec3 sphereRGB = vec3(fresnel);

  
  // gl_FragColor = color;
  gl_FragColor = vec4(sphereRGB, alpha);
}
