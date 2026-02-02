static class BodyModeling
{
    public static string BuildParametricGltf(
        BodyModelBuildRequest request,
        double r,
        double g,
        double b)
    {
        static string F(double value) =>
            value.ToString("0.###", System.Globalization.CultureInfo.InvariantCulture);

        double Safe(double value, double fallback) => value <= 0 ? fallback : value;

        var heightCm = Safe(request.HeightCm, 170);
        var chestCm = Safe(request.ChestCm, 96);
        var waistCm = Safe(request.WaistCm, 80);
        var shoulderCm = Safe(request.ShoulderCm, 44);
        var sleeveCm = Safe(request.SleeveCm, 60);
        var inseamCm = Safe(request.InseamCm, 80);

        var heightM = Math.Clamp(heightCm / 100.0, 1.4, 2.2);
        var shoulderW = Math.Clamp(shoulderCm / 100.0, 0.32, 0.6);
        var chestW = Math.Clamp((chestCm / Math.PI) / 100.0, 0.26, 0.5);
        var waistW = Math.Clamp((waistCm / Math.PI) / 100.0, 0.2, 0.45);
        var pelvisW = Math.Clamp(Math.Max(waistW * 1.08, shoulderW * 0.7), 0.26, 0.55);

        chestW = Math.Max(chestW, shoulderW * 0.85);

        var headH = Math.Clamp(heightM * 0.13, 0.18, 0.28);
        var neckH = Math.Clamp(headH * 0.35, 0.05, 0.12);
        var legH = Math.Clamp(inseamCm / 100.0, heightM * 0.35, heightM * 0.55);
        var torsoH = heightM - legH - headH - neckH;
        if (torsoH < heightM * 0.25)
        {
            torsoH = heightM * 0.25;
            legH = heightM - headH - neckH - torsoH;
        }

        var chestH = torsoH * 0.45;
        var waistH = torsoH * 0.35;
        var pelvisH = torsoH - chestH - waistH;

        var torsoDepth = Math.Max(0.12, chestW * 0.5);
        var waistDepth = Math.Max(0.1, waistW * 0.5);
        var pelvisDepth = Math.Max(0.11, pelvisW * 0.55);

        var headW = Math.Clamp(chestW * 0.45, 0.14, 0.24);
        var headD = headW * 0.9;

        var armH = Math.Clamp(sleeveCm / 100.0, heightM * 0.25, heightM * 0.45);
        var upperArmH = armH * 0.55;
        var forearmH = armH - upperArmH;
        var armW = Math.Clamp(chestW * 0.18, 0.06, 0.12);
        var upperArmW = Math.Clamp(armW * 1.1, 0.06, 0.13);
        var forearmW = Math.Clamp(armW * 0.9, 0.05, 0.11);
        var upperArmD = upperArmW * 0.6;
        var forearmD = forearmW * 0.6;

        var legW = Math.Clamp(waistW * 0.35, 0.08, 0.14);
        var thighH = legH * 0.55;
        var calfH = legH - thighH;
        var thighW = Math.Clamp(legW * 1.1, 0.08, 0.16);
        var calfW = Math.Clamp(legW * 0.9, 0.07, 0.13);
        var thighD = thighW * 0.6;
        var calfD = calfW * 0.6;

        var gap = 0.02;
        var armX = shoulderW / 2 + upperArmW / 2 + gap;
        var hipWidth = Math.Max(pelvisW, waistW);
        var legX = Math.Max(legW / 2 + 0.01, (hipWidth - legW) / 2);

        var pelvisY = legH + pelvisH / 2;
        var waistY = legH + pelvisH + waistH / 2;
        var chestY = legH + pelvisH + waistH + chestH / 2;
        var neckY = legH + pelvisH + waistH + chestH + neckH / 2;
        var headY = legH + pelvisH + waistH + chestH + neckH + headH / 2;

        var upperArmY = legH + pelvisH + waistH + chestH - upperArmH / 2;
        var forearmY = upperArmY - upperArmH / 2 - forearmH / 2;

        var thighY = thighH / 2;
        var calfY = thighH + calfH / 2;

        return $$"""
{
  "asset": {
    "version": "2.0"
  },
  "scene": 0,
  "scenes": [
    {
      "nodes": [
        0
      ]
    }
  ],
  "nodes": [
    {
      "name": "root",
      "children": [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13]
    },
    {
      "name": "head",
      "mesh": 0,
      "translation": [0, {{F(headY)}}, 0],
      "scale": [{{F(headW)}}, {{F(headH)}}, {{F(headD)}}]
    },
    {
      "name": "neck",
      "mesh": 0,
      "translation": [0, {{F(neckY)}}, 0],
      "scale": [{{F(headW * 0.6)}}, {{F(neckH)}}, {{F(headD * 0.6)}}]
    },
    {
      "name": "chest",
      "mesh": 0,
      "translation": [0, {{F(chestY)}}, 0],
      "scale": [{{F(chestW)}}, {{F(chestH)}}, {{F(torsoDepth)}}]
    },
    {
      "name": "waist",
      "mesh": 0,
      "translation": [0, {{F(waistY)}}, 0],
      "scale": [{{F(waistW)}}, {{F(waistH)}}, {{F(waistDepth)}}]
    },
    {
      "name": "pelvis",
      "mesh": 0,
      "translation": [0, {{F(pelvisY)}}, 0],
      "scale": [{{F(pelvisW)}}, {{F(pelvisH)}}, {{F(pelvisDepth)}}]
    },
    {
      "name": "armL_upper",
      "mesh": 0,
      "translation": [-{{F(armX)}}, {{F(upperArmY)}}, 0],
      "scale": [{{F(upperArmW)}}, {{F(upperArmH)}}, {{F(upperArmD)}}]
    },
    {
      "name": "armL_lower",
      "mesh": 0,
      "translation": [-{{F(armX)}}, {{F(forearmY)}}, 0],
      "scale": [{{F(forearmW)}}, {{F(forearmH)}}, {{F(forearmD)}}]
    },
    {
      "name": "armR_upper",
      "mesh": 0,
      "translation": [{{F(armX)}}, {{F(upperArmY)}}, 0],
      "scale": [{{F(upperArmW)}}, {{F(upperArmH)}}, {{F(upperArmD)}}]
    },
    {
      "name": "armR_lower",
      "mesh": 0,
      "translation": [{{F(armX)}}, {{F(forearmY)}}, 0],
      "scale": [{{F(forearmW)}}, {{F(forearmH)}}, {{F(forearmD)}}]
    },
    {
      "name": "legL_thigh",
      "mesh": 0,
      "translation": [-{{F(legX)}}, {{F(thighY)}}, 0],
      "scale": [{{F(thighW)}}, {{F(thighH)}}, {{F(thighD)}}]
    },
    {
      "name": "legL_calf",
      "mesh": 0,
      "translation": [-{{F(legX)}}, {{F(calfY)}}, 0],
      "scale": [{{F(calfW)}}, {{F(calfH)}}, {{F(calfD)}}]
    },
    {
      "name": "legR_thigh",
      "mesh": 0,
      "translation": [{{F(legX)}}, {{F(thighY)}}, 0],
      "scale": [{{F(thighW)}}, {{F(thighH)}}, {{F(thighD)}}]
    },
    {
      "name": "legR_calf",
      "mesh": 0,
      "translation": [{{F(legX)}}, {{F(calfY)}}, 0],
      "scale": [{{F(calfW)}}, {{F(calfH)}}, {{F(calfD)}}]
    }
  ],
  "meshes": [
    {
      "primitives": [
        {
          "attributes": {
            "POSITION": 0
          },
          "indices": 1,
          "material": 0
        }
      ]
    }
  ],
  "materials": [
    {
      "pbrMetallicRoughness": {
        "baseColorFactor": [
          {{F(r)}},
          {{F(g)}},
          {{F(b)}},
          1.0
        ]
      },
      "extensions": {
        "KHR_materials_unlit": {}
      }
    }
  ],
  "extensionsUsed": [
    "KHR_materials_unlit"
  ],
  "buffers": [
    {
      "uri": "data:application/octet-stream;base64,AAAAvwAAAL8AAAA/AAAAPwAAAL8AAAA/AAAAPwAAAD8AAAA/AAAAvwAAAD8AAAA/AAAAvwAAAL8AAAC/AAAAPwAAAL8AAAC/AAAAPwAAAD8AAAC/AAAAvwAAAD8AAAC/AAABAAIAAAACAAMAAQAFAAYAAQAGAAIABQAEAAcABQAHAAYABAAAAAMABAADAAcAAwACAAYAAwAGAAcABAAFAAEABAABAAAA",
      "byteLength": 168
    }
  ],
  "bufferViews": [
    {
      "buffer": 0,
      "byteOffset": 0,
      "byteLength": 96,
      "target": 34962
    },
    {
      "buffer": 0,
      "byteOffset": 96,
      "byteLength": 72,
      "target": 34963
    }
  ],
  "accessors": [
    {
      "bufferView": 0,
      "byteOffset": 0,
      "componentType": 5126,
      "count": 8,
      "type": "VEC3",
      "min": [
        -0.5,
        -0.5,
        -0.5
      ],
      "max": [
        0.5,
        0.5,
        0.5
      ]
    },
    {
      "bufferView": 1,
      "byteOffset": 0,
      "componentType": 5123,
      "count": 36,
      "type": "SCALAR"
    }
  ]
}
""";
    }

    public static string? FindUploadById(string id, string uploadRoot, string usersDir)
    {
        var direct = Directory.GetFiles(uploadRoot, $"{id}.*", SearchOption.TopDirectoryOnly)
            .FirstOrDefault();
        if (direct != null) return direct;

        return Directory.GetFiles(usersDir, $"{id}.*", SearchOption.TopDirectoryOnly)
            .FirstOrDefault();
    }
}
