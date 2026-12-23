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
    // Low-frequency waves move the silhouette continuously around the rim.
    // Using the unit vector avoids a seam at the polar angle wrap.
    p /= 0.925 + 0.026*sin(t*1.65) + 0.061*uEnergy;
    float r = length(p);
    vec2 n = p / max(0.001, r);
    vec2 a = vec2(n.x*n.x-n.y*n.y, 2.0*n.x*n.y);
    vec2 b = vec2(a.x*n.x-a.y*n.y, a.y*n.x+a.x*n.y);
    float roll = dot(a,vec2(cos(t*1.27),sin(t*1.27)));
    float wave = dot(b,vec2(sin(t*1.78),cos(t*1.78)));
    float ripple = sin(5.1*n.x+t*1.4)*cos(4.6*n.y-t*1.1);
    float edge = 1.0 + (0.040*roll + 0.037*wave + 0.018*ripple)*(1.0+0.62*uEnergy);
    float d = r/edge;
    if (d > 1.17) {
        fragColor = vec4(0.0);
        return;
    }
    float feather = 0.024 + 0.012*uEnergy;
    float body = 1.0-smoothstep(1.0-feather,1.0+feather,d);
    float aura = 1.0-smoothstep(0.985,1.165,d);
    vec3 halo = vec3(0.27,0.59,1.0)*aura*aura*(0.34+0.26*uEnergy);
    if (d >= 1.04) {
        fragColor = vec4(halo,halo.b);
        return;
    }
    float z = sqrt(max(0.0,1.0-d*d));
    vec2 q = p / (0.62 + 0.38*z);
    // The two cloud layers curl in opposite directions.
    float tilt = 0.30*sin(t*0.86) + 0.15*sin(t*1.5)*uEnergy;
    q = vec2(q.x*cos(tilt)-q.y*sin(tilt),q.y*cos(tilt)+q.x*sin(tilt));
    float drift = t*0.23;
    float turbulence = billows(1.95*q + vec2(-drift,0.28*sin(t*0.61)));
    float swell = 0.20*sin(3.3*q.x + t*1.17) + 0.15*cos(2.5*q.x - t*0.94);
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
    vec2 sun = vec2(0.57+0.17*cos(t*0.89),-0.44+0.22*sin(t*0.89));
    float light = max(0.0,1.0-length(p-sun)*1.04);
    color = mix(color,vec3(1.0,0.74,0.36),light*light*(0.94+uFocus*0.24));
    float glint = 0.5 + 0.5*dot(n,vec2(cos(t*1.36),sin(t*1.36)));
    float rim = smoothstep(0.79,1.01,d);
    color = mix(color,pearl,rim*rim*(0.34+0.54*glint));
    float alpha = body + (1.0-body)*halo.b;
    fragColor = vec4(mix(halo,min(color,vec3(1.0)),body),alpha);
}
