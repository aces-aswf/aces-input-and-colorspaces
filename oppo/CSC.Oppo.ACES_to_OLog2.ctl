// SPDX-License-Identifier: Apache-2.0
// Copyright Contributors to the ACES Project.

// <ACEStransformID>urn:ampas:aces:transformId:v2.0:CSC.oppo.ACES_to_O-Log2_BT2020.a2.v3</ACEStransformID>
// <ACESuserName>ACES2065-1 to O-Log2</ACESuserName>

//
// ACES Color Space Conversion - ACES2065-1 to oppo O-Log2 (v3)
//
// converts ACES2065-1 (AP0 w/ linear encoding) to
//          O-Log2 (O-Log2 v3 w/ Rec.2020 encoding) 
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
const float ACES_TO_REC2020_MAT[3][3] = calculate_rgb_to_rgb_matrix(AP0, 
                                                                    REC2020_PRI,
                                                                    CONE_RESP_MAT_CAT02);

// OLog2 Curve Encoding Function
float relativeSceneLinearToNormalizedOLog2( float x) {

    const float delta = 0.69336945;
    const float gamma = 0.08550479;
    const float beta  = 0.00964052;
    const float c     = 47.28711236;
    const float R0    = -0.05641088;

	float out;
	if (x >= 0.01)
	{
        out = gamma * log2(x + beta) + delta;
	}
	else if (x >= R0)
	{
        out = c * (x - R0) * (x - R0);
	}
	else
	{
		out = 0.0;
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
    float aces[3] = {rIn, gIn, bIn};

    float lin_rec2020[3] = mult_f3_f33(aces, ACES_TO_REC2020_MAT);

    float OLog2[3];
    OLog2[0] = relativeSceneLinearToNormalizedOLog2( lin_rec2020[0]);
    OLog2[1] = relativeSceneLinearToNormalizedOLog2( lin_rec2020[1]);
    OLog2[2] = relativeSceneLinearToNormalizedOLog2( lin_rec2020[2]);

    rOut = OLog2[0];
    gOut = OLog2[1];
    bOut = OLog2[2];
    aOut = aIn;
}
