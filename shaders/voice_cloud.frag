#include <flutter/runtime_effect.glsl>

uniform float uSize;
uniform float uTime;
uniform float uEnergy;
uniform float uFocus;
out vec4 fragColor;

// Smooth noise in sphere coordinates keeps the cloud banks curved at the rim.
float hash21(vec2 p) {
    vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
    q += dot(q, q.yzx + 33.33);
    return fract((q.x + q.y) * q.z);
}

float cloudNoise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f*f*(3.0-2.0*f);
    return mix(mix(hash21(i), hash21(i+vec2(1.0,0.0)), f.x),
               mix(hash21(i+vec2(0.0,1.0)), hash21(i+vec2(1.0)), f.x), f.y);
}

float billows(vec2 p) {
    float n = 0.0;
    float weight = 0.54;
    for (int i = 0; i < 5; ++i) {
        n += weight * cloudNoise(p);
        p = vec2(1.68*p.x - 1.19*p.y, 1.19*p.x + 1.68*p.y) + 7.23;
        weight *= 0.48;
    }
    return n;
}

void main() {
    float t = uTime;
    vec2 p = (FlutterFragCoord().xy/uSize - 0.5)*2.54;
    p /= 0.93 + 0.018*sin(t*1.8) + 0.064*uEnergy;
    float r = length(p);
    float edge = 1.0 + (0.008 + 0.028*uEnergy) *
        (sin(4.0*p.x + t*2.6)*cos(5.0*p.y - t*1.7) + sin(6.0*p.y + t)*0.45);
    float d = r/edge;
    if (d > 1.01) {
        fragColor = vec4(0.0);
        return;
    }
    float z = sqrt(max(0.0,1.0-d*d));
    vec2 q = p / (0.62 + 0.38*z);
    float drift = t*0.14;
    float turbulence = billows(1.95*q + vec2(-drift,0.28*sin(t*0.61)));
    float swell = 0.17*sin(3.3*q.x + t*0.82) + 0.13*cos(2.5*q.x - t*0.74);
    float h = q.y + swell + (turbulence-0.5)*(0.91+uEnergy*0.51);
    vec2 uv = vec2(q.x - drift, h*1.25);
    float nearCloud = billows(uv*3.3 + vec2(0.0,t*0.12));
    float farCloud = billows(vec2(q.x*3.9+drift,h*6.5-t*0.09));
    float crest = h + 0.68*(nearCloud-0.5);
    float mist = h + 0.46*(farCloud-0.5);
    vec3 sky = mix(vec3(0.04,0.27,0.87),vec3(0.33,0.79,1.0),smoothstep(-1.28,-0.28,q.y));
    vec3 pearl = vec3(0.97,0.995,1.0);
    sky = mix(sky,pearl,smoothstep(-0.53,-0.22,mist)*0.94);
    sky = mix(sky,vec3(0.34,0.64,1.0),smoothstep(-0.24,0.20,mist)*0.70);
    vec3 cloud = mix(pearl,vec3(0.16,0.51,1.0),smoothstep(0.01,0.46,crest));
    cloud = mix(cloud,vec3(0.055,0.22,0.81),smoothstep(0.37,0.94,mist));
    vec3 color = mix(sky,cloud,smoothstep(-0.10,0.035,crest));
    float light = max(0.0,1.0-length(p-vec2(0.69,-0.48))*1.03);
    color = mix(color,vec3(1.0,0.74,0.36),light*light*(0.92 + uFocus*0.26));
    color += vec3(0.09,0.095,0.11)*smoothstep(0.62,1.0,d);
    color += vec3(0.24,0.36,0.46)*pow(d,22.0);
    float alpha = 1.0-smoothstep(0.986,1.005,d);
    fragColor = vec4(min(color,vec3(1.0))*alpha,alpha);
}
