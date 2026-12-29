
// precision mediump float;

#pragma glslify: snoise = require(glsl-noise/simplex/3d);

#pragma glslify: noise2 = require(glsl-noise/simplex/2d);
// #pragma glslify: noise3 = require(glsl-noise/simplex/3d);

attribute vec3 sphere;
attribute vec3 sphereNormal;

varying vec2 vUv;
varying float vProgress;
varying vec3 vSphereNormal;

uniform float uProgress;
uniform float uDelay;       // 0.7
uniform float uSphereScale; // 2.0
uniform float uTick;
uniform float uFreq; // 周波数 0.02
uniform float uNoiseLevel; // .2
uniform float uNoiseFreq;  // 1


void main() {
	vUv = uv;
	float time = uTick * uFreq;

	// distance ... 中央からの距離を取り、0 〜 0.7の値の範囲を算出
	// → 各頂点で遅延を持たせる
  //   planeの中央ほど、小さい値のdelayとなる(中央は0)。
  // → delay ... 0 〜 約0.5
  // ※ あくまでもいまはplaneのuvを扱っている。
	float delay = distance(uv, vec2(.5, .5)) * uDelay;

	// uProgressは0〜1で、delayを引くことでprogressが0にならない状態が生まれる
	// → 球体から平面に完全に移行しない頂点が生まれる
	// → 1. + uDelay で、1を下回らない値を作る
  // float progress = uProgress;
  // float progress = uProgress - uDelay; // uDelay ... 0.7。端の頂点まで1とならない。
  // float progress = uProgress * (1. + uDelay); // 1.7 - (0 〜 0.5)
	float progress = uProgress * (1. + uDelay) - delay;

	progress = clamp(progress, 0., 1.); // 0 〜　1の範囲内に収める
	vProgress = progress;

	vec3 s = sphere * uSphereScale; // 2.0。sphereの頂点

	// 法線にノイズを掛け合わせていく
  float noise = snoise(vec3(sphereNormal.x * uNoiseFreq, sphereNormal.y * uNoiseFreq, (sphereNormal.z - time) * uNoiseFreq));

	// 法線にノイズを掛け合わせた値。→ fragmentで使う。
  // sphereNormal ... 3次元ベクトル。x,y,zで1つのベクトルを作り、長さが１
  // noise ... -1 〜 1
  // noise * uNoiseLevel = -0.2 〜 2.0
  // 0.8 〜 1.2を法線にかけた値となる。
	vSphereNormal = sphereNormal * (1. + noise * uNoiseLevel);
	
	// s += s * noise * uNoiseLevel; // sphereの頂点を動かす

	vec3 p = position;

	vec3 pos = mix(s, p, progress);

	gl_Position = projectionMatrix * modelViewMatrix * vec4(pos, 1.);
}