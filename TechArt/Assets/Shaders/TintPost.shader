Shader "Custom/TintPostProcess"
{
    Properties
    {
        _StartPosition ("Ripple Position", Vector) = (0.5, 0.5, 0, 0)
        _Strength ("Ripple Strength", Float) = 0.03
        _Frequency ("Ripple Frequency", Float) = 30
        _Speed ("Ripple Speed", Float) = 6
    }
    SubShader
    {
        Tags { "RenderPipeline"="UniversalPipeline" }

        Pass
        {
            Name "FullscreenPass"
            ZWrite Off
            Cull Off

            HLSLPROGRAM

            #pragma vertex Vert
            #pragma fragment Frag

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

            TEXTURE2D(_BlitTexture);
            SAMPLER(sampler_BlitTexture);

            float4 _StartPosition;
            float _RippleStepSize;
            float _RippleAmount;
            float _Strength;
            float _Frequency;
            float _Speed;

            struct Varyings
            {
                float4 positionHCS : SV_POSITION;
                float2 uv : TEXCOORD0;
            };

            Varyings Vert(uint vertexID : SV_VertexID)
            {
                Varyings o;

                o.uv = float2((vertexID << 1) & 2, vertexID & 2);
                o.positionHCS = float4(o.uv * 2.0 - 1.0, 0, 1);
                o.uv.y = 1.0 - o.uv.y;

                return o;
            }

            half4 Frag(Varyings i) : SV_Target
            {
                float2 uv = i.uv;

                float2 dir = uv - _StartPosition;

                float dist = length(dir);

                float wave = sin(dist * _Frequency - _Time.y * _Speed);

                float2 offset = normalize(dir) * wave * _Strength;
                
                float2 rippledUV = uv + offset;

                half4 col = SAMPLE_TEXTURE2D(_BlitTexture, sampler_BlitTexture, rippledUV);

                return col;
            }

            ENDHLSL
        }
    }
}