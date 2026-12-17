// SPDX-License-Identifier: Apache-2.0
// Copyright Contributors to the ACES Project.

// <ACEStransformID>urn:ampas:aces:transformId:v2.0:CSC.oppo.O-Log2_BT2020_to_ACES.a2.v3</ACEStransformID>
// <ACESuserName>O-Log2 to ACES2065-1</ACESuserName>

//
// ACES Color Space Conversion - oppo O-Log2 (v3) to ACES2065-1
//
// converts O-Log2 (O-Log2 v3 w/ Rec.2020 encoding) to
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
const float REC2020_2_ACES_MAT[3][3] = calculate_rgb_to_rgb_matrix(REC2020_PRI, 
                                                                   AP0,
                                                                   CONE_RESP_MAT_CAT02);

// O-Log2 Curve Decoding Function
// P >= Pt : R = 2^((P - delta) / gamma) - beta
// 0 <= P < Pt : R = sqrt(P / c) + R0
// P < 0 : R = R0
float normalizedOLog2ToRelativeSceneLinear( float x) {

    const float Pt    = 0.208555316;
    const float delta = 0.69336945;
    const float gamma = 0.08550479;
    const float beta  = 0.00964052;
    const float c     = 47.28711236;
    const float R0    = -0.05641088;

    float out;
	if (x >= Pt)
	{
        out = pow(2.0, (x - delta) / gamma) - beta;
	}
	else if (x >= 0.0)
	{
		out = sqrt(x / c) + R0;
	}
	else
	{
		out = R0;
	}
	return out;
}


void main(
    input varying float rIn,
    input varying float gIn,
    input varying float bIn,
    input varying float aIn,
    output varying float rOut,
    output varying float gOut,
    output varying float bOut,
    output varying float aOut)
{
    float OLog2[3] = {rIn, gIn, bIn};

    float lin_rec2020[3];
    lin_rec2020[0] = normalizedOLog2ToRelativeSceneLinear( OLog2[0]);
    lin_rec2020[1] = normalizedOLog2ToRelativeSceneLinear( OLog2[1]);
    lin_rec2020[2] = normalizedOLog2ToRelativeSceneLinear( OLog2[2]);

    float aces[3] = mult_f3_f33(lin_rec2020, REC2020_2_ACES_MAT);
    rOut = aces[0];
    gOut = aces[1];
    bOut = aces[2];
    aOut = aIn;
}
