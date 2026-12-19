// SPDX-License-Identifier: Apache-2.0
// Copyright Contributors to the ACES Project.

// <ACEStransformID>urn:ampas:aces:transformId:v2.0:CSC.Nikon.ACES_to_NLog_BT2020.a2.v1</ACEStransformID>
// <ACESuserName>ACES2065-1 to Nikon N-Log BT.2020</ACESuserName>

//
// ACES Color Space Conversion - ACES2065-1 to Nikon N-Log BT.2020
//
// converts ACES2065-1 (AP0 w/ linear encoding) to
//          Nikon N-Log / BT.2020
//

import "Lib.Academy.Utilities";
import "Lib.Academy.ColorSpaces";

const Chromaticities AP0 = // ACES Primaries from SMPTE ST2065-1
    {
        {0.73470, 0.26530},
        {0.00000, 1.00000},
        {0.00010, -0.07700},
        {0.32168, 0.33767}};

const Chromaticities REC2020_PRI =
    {
        {0.70800, 0.29200},
        {0.17000, 0.79700},
        {0.13100, 0.04600},
        {0.31270, 0.32900}};

const float ACES_to_REC2020_MAT[3][3] = calculate_rgb_to_rgb_matrix(AP0,
                                                                    REC2020_PRI);

float linear_to_NLog(input varying float y)
{
    float code;

    if (y < 0.328)
    {
        float value = y + 0.0075;
        if (value < 0.0)
        {
            code = -650.0 * pow(-value, 1.0 / 3.0);
        }
        else
        {
            code = 650.0 * pow(value, 1.0 / 3.0);
        }
    }
    else
    {
        code = 150.0 * log(y) + 619.0;
    }

    return code / 1023.0;
}

void main(input varying float rIn,
          input varying float gIn,
          input varying float bIn,
          input varying float aIn,
          output varying float rOut,
          output varying float gOut,
          output varying float bOut,
          output varying float aOut)
{
    float aces[3] = {rIn, gIn, bIn};

    float lin_2020[3] = mult_f3_f33(aces, ACES_to_REC2020_MAT);

    float NLog[3];
    NLog[0] = linear_to_NLog(lin_2020[0]);
    NLog[1] = linear_to_NLog(lin_2020[1]);
    NLog[2] = linear_to_NLog(lin_2020[2]);

    rOut = NLog[0];
    gOut = NLog[1];
    bOut = NLog[2];
    aOut = aIn;
}
