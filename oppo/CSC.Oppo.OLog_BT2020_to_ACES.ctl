// SPDX-License-Identifier: Apache-2.0
// Copyright Contributors to the ACES Project.

// <ACEStransformID>urn:ampas:aces:transformId:v2.0:CSC.Oppo.OLog_BT2020_to_ACES.a2.v1</ACEStransformID>
// <ACESuserName>Oppo O-Log BT.2020 to ACES2065-1</ACESuserName>

//
// ACES Color Space Conversion - Oppo O-Log BT.2020 to ACES2065-1
//
// converts Oppo O-Log / BT.2020 to
//          ACES2065-1 (AP0 w/ linear encoding)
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

// ITU-R BT.2020 -to- ACES conversion matrix
const float REC2020_to_ACES_MAT[3][3] = calculate_rgb_to_rgb_matrix(REC2020_PRI,
                                                                    AP0);

float OLog_to_linear(input varying float P)
{
    const float gamma = 0.139;
    const float beta = 0.019;
    const float delta = 0.614;

    return exp((P - delta) / gamma) - beta;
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
    float lin_2020[3];
    lin_2020[0] = OLog_to_linear(rIn);
    lin_2020[1] = OLog_to_linear(gIn);
    lin_2020[2] = OLog_to_linear(bIn);

    float ACES[3] = mult_f3_f33(lin_2020, REC2020_to_ACES_MAT);

    rOut = ACES[0];
    gOut = ACES[1];
    bOut = ACES[2];
    aOut = aIn;
}
