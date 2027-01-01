# NVIDIA Image Scaling in example 289

[NVIDIA Image Scaling SDK v1.0.3](https://github.com/NVIDIAGameWorks/NVIDIAImageScaling/tree/35e13ba316c98eeecf16f37eae70ce88019911f6) supplies the following unmodified files under the [MIT license](licence.txt).

| Local file | Upstream path | Git blob |
| --- | --- | --- |
| NIS_Scaler.h | NIS/NIS_Scaler.h | 02f645c2c01b0235d340d25c6cfc913000f7cc1b |
| NIS_Config.h | NIS/NIS_Config.h | b8982217d7c4ad99a4725af54336d7a5b24de443 |
| licence.txt | licence.txt | 68a4742eaa8ba10ba4b25b809d92f45ae89b0055 |

The local GLSL entry point follows the SDK's [GLSL binding layout](https://github.com/NVIDIAGameWorks/NVIDIAImageScaling/blob/35e13ba316c98eeecf16f37eae70ce88019911f6/NIS/NIS_Main.glsl). It calls NVScaler in full precision on display-referred SDR colors. The host uses NVScalerUpdateConfig and uploads both SDK coefficient tables. The single input and both results are read back to verify the comparison before display.
