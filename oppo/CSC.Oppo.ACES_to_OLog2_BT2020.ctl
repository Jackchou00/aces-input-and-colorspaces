// SPDX-License-Identifier: Apache-2.0
// Copyright Contributors to the ACES Project.

// <ACEStransformID>urn:ampas:aces:transformId:v2.0:CSC.Oppo.ACES_to_OLog2_BT2020.a2.v1</ACEStransformID>
// <ACESuserName>ACES2065-1 to Oppo O-Log2 BT.2020</ACESuserName>

//
// ACES Color Space Conversion - ACES2065-1 to Oppo O-Log2 BT.2020
//
// converts ACES2065-1 (AP0 w/ linear encoding) to
//          Oppo O-Log2 / BT.2020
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

float linear_to_OLog2(input varying float x)
{
    return 0.0855 * log2(x + 0.0096) + 0.693;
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

    float OLog2[3];
    OLog2[0] = linear_to_OLog2(lin_2020[0]);
    OLog2[1] = linear_to_OLog2(lin_2020[1]);
    OLog2[2] = linear_to_OLog2(lin_2020[2]);

    rOut = OLog2[0];
    gOut = OLog2[1];
    bOut = OLog2[2];
    aOut = aIn;
}
