// SPDX-License-Identifier: Apache-2.0
// Copyright Contributors to the ACES Project.

// <ACEStransformID>urn:ampas:aces:transformId:v2.0:CSC.Xiaomi.ACES_to_MiLog_BT2020.a2.v1</ACEStransformID>
// <ACESuserName>ACES2065-1 to Xiaomi Mi-Log BT.2020</ACESuserName>

//
// ACES Color Space Conversion - ACES2065-1 to Xiaomi Mi-Log BT.2020
//
// converts ACES2065-1 (AP0 w/ linear encoding) to
//          Xiaomi Mi-Log / BT.2020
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

// ACES -to- ITU-R BT.2020 conversion matrix
const float ACES_to_REC2020_MAT[3][3] = calculate_rgb_to_rgb_matrix(AP0,
                                                                    REC2020_PRI);

float linear_to_MiLog(float R)
{
    const float R_0 = -0.09023729;
    const float R_t = 0.01974185;
    const float c = 18.10531998;
    const float beta = 0.01384578;
    const float gamma = 0.09271529;
    const float delta = 0.67291850;

    if (R >= R_t)
    {
        return gamma * log2(R + beta) + delta;
    }
    else if (R >= R_0)
    {
        return c * pow(R - R_0, 2.0);
    }
    else
    {
        return 0.0;
    }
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

    float MiLog[3];
    MiLog[0] = linear_to_MiLog(lin_2020[0]);
    MiLog[1] = linear_to_MiLog(lin_2020[1]);
    MiLog[2] = linear_to_MiLog(lin_2020[2]);

    rOut = MiLog[0];
    gOut = MiLog[1];
    bOut = MiLog[2];
    aOut = aIn;
}
