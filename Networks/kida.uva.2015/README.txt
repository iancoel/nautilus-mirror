Modifications in gas_reactions_kida.uva.2015.in

---------------------------------------------------------------------------------------------------------------------------------------------------------------------
Change:
CN         H2CO                   HCN        HCO                                           2.600e-10 -4.700e-01  8.260e+02 2.00e+00 0.00e+00 logn  4     10    800  3
to:
H2CO       CN                     HCN        HCO                                           1.000E-11 -4.000E-01  0.000E+00 0.00e+00 0.00e+00 logn  4  -9999   9999  3
---------------------------------------------------------------------------------------------------------------------------------------------------------------------

---------------------------------------------------------------------------------------------------------------------------------------------------------------------
Change:
C          CH3OH                  HCO        CH3                                           3.000e-11 -1.300e+00  2.000e+01 1.40e+00 1.00e+01 logn  4     50    300  3
to:
CH3OH      C                      CH3        HCO                                           3.000E-10  0.000E+00  0.000E+00 0.00e+00 0.00e+00 logn  4  -9999   9999  3
---------------------------------------------------------------------------------------------------------------------------------------------------------------------

---------------------------------------------------------------------------------------------------------------------------------------------------------------------
Change:
OH         H2CO                   H2O        HCO                                           1.000e-11  0.000e+00  0.000e+00 2.00e+00 0.00e+00 logn  4     10    300  3
to:
H2CO       OH                     H2O        HCO                                           1.000E-11 -6.000E-01  0.000E+00 0.00e+00 0.00e+00 logn  4  -9999   9999  3
---------------------------------------------------------------------------------------------------------------------------------------------------------------------

---------------------------------------------------------------------------------------------------------------------------------------------------------------------
I kept:
CO         CH4+                   CH3        HCO+                                          1.000e+00  1.020e-09  2.510e-01 2.00e+00 0.00e+00 logn  4     10    800  5
rather than:
CH4+       CO                     HCO+       CH3                                           1.000E+00  7.600E-10  0.280E+00 0.00e+00 0.00e+00 logn  4  -9999   9999  5
---------------------------------------------------------------------------------------------------------------------------------------------------------------------

Reactions have been added to both the gas-phase and the surface networks to include the reactions from Ruaud et al. (2014).

July 2, 2015: 
Correction of the T range for:
O          OH                     H          O2                                            3.500e-11  0.000e+00  0.000e+00 1.29e+00 0.00e+00 logn  4     51    149  3  2126 2  2
Because it was not complementary to the next value.
Removing the reactions:
!JH         JCH3CHO                JCH3OCH2                                                 1.000E+00  0.000E+00  0.000E+00 0.00E+00 0.00E+00   NA 21  -9999   9999  0 10040 1  1
!JH         JCH3CHO                CH3OCH2                                                  1.000E+00  0.000E+00  0.000E+00 0.00E+00 0.00E+00   NA 21  -9999   9999  0 10041 1  1
Because the products are not correct (JC advice)

August 20, 2015: All reactions for ITYPE 21 (previously CRID reactions) have been removed. They are not necessary anymore. VW


September 21, 2015 Changing the binding energy of atomic O on Porous water ice from He et al. (2015). VW
October 23, 2015: Corrections of some species names in activation_barrier and removal of one reaction (that was there twice) in the grain surface network. VW
November 13, 2015: The surface species K for the bulk have been added. VW/MR
Dec 9, 2015: Many corrections by VW. I made an IDL procedure to run many tests on the data files to check for mistakes.
In surface_parameters.in:
JC7H2 had two binding energies
JCH3O did not have a binding energy
Removing many species from the file that did not exist in the network anymore:
Species Jt-C3H2 does not exist
Species JC3H5 does not exist
Species JC3H7 does not exist
Species JC3H8 does not exist
Species JC4H5 does not exist
Species JHOC does not exist
Species JHON does not exist
Species JNHNO does not exist
Species JNH2NO does not exist
Species JN2H does not exist
Species JCNH2 does not exist
Species JCH3N does not exist
Species JCHNH2 does not exist
Species JCHOH does not exist
Species Kt-C3H2 does not exist
Species KC3H5 does not exist
Species KC3H7 does not exist
Species KC3H8 does not exist
Species KC4H5 does not exist
Species KHOC does not exist
Species KHON does not exist
Species KNHNO does not exist
Species KNH2NO does not exist
Species KN2H does not exist
Species KCNH2 does not exist
Species KCH3N does not exist
Species KCHNH2 does not exist
Species KCHOH does not exist

There was also a problem of format for the mass of some species.

In the activation_energy file: changing the name of JHC7H for JC7H2. Removing a reaction with JHOC, which does not exist. Changing the name of JCH3OCH into JCH3CHO.
In the grain_reaction file: there were a number of reactions that had the same id, which should not or were present two times (mostly for C2H6).
----------------------

January 8th, 2016 VW
Correcting some photo-evaporation rates (66 and 67) for which the yield in the grain_reactions file was set to 1 instead of 1e-3.
