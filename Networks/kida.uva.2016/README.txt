M. Ruaud January 11, 2016

Starting from the latest kida.uva.2015, this is a new version of the chemistry for the 3 phase model. Everthing is described in Ruaud et al. (2016)

Main difference with kida.uva.2015: 
- the chemistry of the mantle has been included (so for species K). 
- The photodesortpion yields have been set to 1e-4 for all species. 
- The binding energy of H2 and H have been changed.
- For K species, the ED of species (except for atoms) have been changed to give the same diffusion energy as water.
- The surface reaction JH2 + JCN -> JHNC has been added (with the activation energy as well).
- No modification in the gas-phase reactions
- Reaction JN + JCH2OH has been commented (why?)

--------------------------------

Jan 19 2016, VW
Removing reaction JH2 + JCN -> JHNC because the barrier is very likely much larger for this one. Since we do not know, better removing it.

April 19 2016, VW
Changing some references for the ED and Eb. Also, now the diffusion barrier for H2 is computed as for the other species using the fraction of ED provided in the parameter file.