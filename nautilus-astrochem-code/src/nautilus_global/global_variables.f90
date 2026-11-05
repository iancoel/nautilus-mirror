!******************************************************************************
! MODULE: global_variables
!******************************************************************************
!
! DESCRIPTION:
!> @brief Contains global variables and parameters
!
!******************************************************************************

module global_variables
   use, intrinsic :: iso_fortran_env
   use configuration, only: filenames_t, network_filenames_t, get_default_filenames, get_default_network_filenames, behavior_flags_t, get_default_behavior_flags
   use numerical_types
   implicit none(type, external)

   public

   character(len=:), allocatable :: netcdf_filename !< If present, the name of the file to use with netcdf.
   logical :: enable_netcdf_support = .false. !< Will be set to `.true.` if `netcdf_filename` have been set.
   !< This is not managed by parameters.in anymore

   type(filenames_t) :: input_filenames !< Used to regroup the filenames of the inputs
   type(network_filenames_t) :: network_filenames !< Used to regroup the filenames of the inputs
   type(behavior_flags_t) :: behavior_flags !< Used to regroup flag to control behavior of logs, testing,...

   ! These 3 parameters are only intended to easy the transition when one want to add a reactant or a
   !! product (product are fairly easy, reactant are not). But some things needed to be modified in the
   !! code anyway when you want to add either a reactant or a product
   integer, parameter :: MAX_REACTANTS = 3 !< The maximum number of reactants for one reaction.
   !! Do not think that changing this parameter alone is sufficient to allow the code to handle it directly !!
   integer, parameter :: MAX_PRODUCTS = 5 !< The maximum number of products for one reaction.
   !! Do not think that changing this parameter alone is sufficient to allow the code to handle it directly !!
   integer, parameter :: MAX_COMPOUNDS = MAX_REACTANTS + MAX_PRODUCTS !< Total maximum number of compounds for one reaction (reactants + products)
   !! Warning: If this number change, get_jacobian(N, T, Y, J, IAN, JAN, PDJ) must be actualised, since each reactant and product has
   !! its own variable, a new one must be created for the new column possible.

   integer, parameter :: REACTION_STR_LEN = 14*(MAX_REACTANTS + MAX_PRODUCTS) - 2 + 10 !< Length of a reaction by using ` + ` and ` -> `

   integer :: nb_reactions !< total number of reactions
   integer :: nb_species !< total number of species. Species are ordered. First, there are the nb_gaseous_species ones, and after, the nb_surface_species ones.
   integer :: nb_gaseous_species !< number of species that are gaseous
   integer :: nb_surface_species !< number of species that are on the surface of grains
   integer :: NB_PRIME_ELEMENTS !< Number of prime element that compose molecules, such as H, He, C and so on.
   integer :: nb_species_for_grain !< number of species involved in grain surface reactions (can be gas or grain phase elements)
   integer :: nb_surface_reactions !< number of reactions on the grain surface
   integer :: nb_species_for_gas !< number of species involved in gas phase reactions (can be gas or grain phase elements)
   integer :: nb_gas_phase_reactions !< number of reactions in gas phase
   real(double_precision), parameter :: MINIMUM_RATE_COEFFICIENT = 1.0D-50 !< Minimum rate coefficient (Below, coefficients are forced to 0)
   real(double_precision), parameter :: K_B = 1.3806488d-16 !< Boltzmann constant in CGS (cm^2 g s^⁻2 K-1)
   real(double_precision), parameter :: PLANCK_CONSTANT = 6.62565d-27 !< Planck constant in CGS (erg.s or g cm2 s-1)
   real(double_precision), parameter :: SPEED_OF_LIGHT = 2.99792458d10 !< speed of light in CGS (cm/s)
   real(double_precision), parameter :: PI = 3.1415926535898d0 !< The number Pi
   real(double_precision), parameter :: H_BARRE = 1.054571628d-27 !< Reduced Planck constant h/2*pi in CGS (g cm2 s-1)
   real(double_precision), parameter :: AMU = 1.66053892d-24 !< Atomic mass unit in g
   real(double_precision), parameter :: ELECTRON_MASS = 0.000548579909d0 !< Electron mass in AMU (close to 1/1836)
   real(double_precision), parameter :: AVOGADRO = 6.02214129d23 !< avogadro number : number of atom in 1 mol
   real(double_precision), parameter :: YEAR = 3.15576d7 !< one year in seconds
   real(double_precision), parameter :: AU = 1.49597871d13 !< Astronomical unit in cm (mean earth-sun distance)

   real(double_precision) :: RELATIVE_TOLERANCE !< relative tolerance parameter (scalar) of DLSODES (of the ODEPACK package to solve ODE's)
   real(double_precision) :: ABSOLUTE_TOLERANCE = 1.0d-99 !< absolute tolerance parameter (scalar) of DLSODES (of the ODEPACK package to solve ODE's)

   real(double_precision) :: EVAPORATION_RATES_H2 !< evaporation rate for H2 [s-1]. We sum all
   !! the processes that are not time dependent. This is used for the encounter desorption process
   real(double_precision) :: EVAPORATION_RATES_TEMPO_H2 !< evaporation rate.Here we add to EVAPORATION_RATES_H2
   !! the time dependent processes.
   real(double_precision) :: ED_H2 !< Binding energy of H2 over itself

   ! Name of key species
   character(len=11) :: YH = 'H          ' !< Gas phase Hydrogen
   character(len=11) :: YN2 = 'N2         ' !< Gas phase N2
   character(len=11) :: YJH = 'JH         ' !< Hydrogen on grains
   character(len=11) :: YH2 = 'H2         ' !< Gas phase Dihydrogen
   character(len=11) :: YJH2 = 'JH2        ' !< Dihydrogen on grains
   character(len=11) :: YJO = 'JO         ' !< Oxygen on grains
   character(len=11) :: YHE = 'He         ' !< Gas phase Helium
   character(len=11) :: YHEP = 'He+        ' !< Gas phase Helium+
   character(len=11) :: YE = 'e-         ' !< Gas phase electrons
   character(len=11) :: YGRAIN = 'GRAIN0     ' !< Grain
   character(len=11) :: YCO = 'CO         ' !< Gas phase CO
   character(len=11) :: YKH = 'KH         ' !< Hydrogen on grains
   character(len=11) :: YKH2 = 'KH2        ' !< Dihydrogen on grains

   integer :: INDCO !< Index corresponding to CO in nb_species length arrays
   integer :: INDN2 !< Index corresponding to N2 in nb_species length arrays
   integer :: INDH2 !< Index corresponding to H2 in nb_species length arrays
   integer :: INDJH !< Index corresponding to JH in nb_species length arrays
   integer :: INDH !< Index corresponding to H in nb_species length arrays
   integer :: INDHE !< Index corresponding to He in nb_species length arrays
   integer :: INDEL !< Index corresponding to e- in nb_species length arrays
   integer :: INDGRAIN !< Index corresponding to GRAIN0 in nb_species length arrays
   integer :: INDGRAIN_MINUS !< Index corresponding to GRAIN- in nb_species length arrays

   ! 3 phase model
   real(double_precision) :: sumlaysurfsave !< Total number of layers on the grain surface
   real(double_precision) :: sumlaymantsave !< Total number of layers on the grain mantle
   real(double_precision) :: rate_tot_acc, rate_tot_des, rate_tot
   real(double_precision) :: nb_active_lay = 2.0D+00

   ! Arrays about prime elements
   real(double_precision), allocatable, dimension(:) :: INITIAL_ELEMENTAL_ABUNDANCE !< dim(NB_PRIME_ELEMENTS) Store abundances
   !! (relative to H) for all elemental species before running the simulation [number ratio]
   real(double_precision), allocatable, dimension(:) :: elemental_mass !< dim(NB_PRIME_ELEMENTS) elemental mass [a.m.u]
   character(len=11), allocatable, dimension(:) :: element_name !< dim(NB_PRIME_ELEMENTS) name of the prime elements
   integer, allocatable, dimension(:) :: PRIME_ELEMENT_IDX ! < dim(NB_PRIME_ELEMENTS) Tell for each prime element its index in the global array of all elements.

   ! Arrays about species
   character(len=11), allocatable, dimension(:) :: species_name !< dim(nb_species)
   integer, allocatable, dimension(:, :) :: species_composition !< dim(NB_PRIME_ELEMENTS,nb_species) number of atom of each element composition the given species.
   real(double_precision), allocatable, dimension(:, :) :: abundances !< dim(nb_species,spatial_resolution) Species abundances (relative to H) [number ratio]
   real(double_precision), allocatable, dimension(:, :) :: elemental_abundance_s !< dim(NB_PRIME_ELEMENTS,spatial_resolution)

   real(double_precision), allocatable, dimension(:) :: SPECIES_MASS !< dim(nb_species) Species mass [a.m.u]
   real(double_precision), allocatable, dimension(:) :: STICK_SPEC !< dim(nb_species) Species sticking probability
   real(double_precision), allocatable, dimension(:) :: THERMAL_HOPING_RATE !< dim(nb_species) Diffusion rate by thermal hopping [s-1]:
   !! 1/time required for an adsorbed particle to sweep over a number of sites equivalent to the whole grain surface
   !real(double_precision), allocatable, dimension(:) :: CR_HOPING_RATE !< dim(nb_species) Diffusion rate by thermal hopping due to cosmic rays heating [s-1]:
   !! 1/time required for an adsorbed particle to sweep over a number of sites equivalent to the whole grain surface
   real(double_precision), allocatable, dimension(:) :: ACCRETION_RATES !< dim(nb_species) Accretion rate for a given species onto the grain surface [s-1]
   real(double_precision), allocatable, dimension(:) :: EVAPORATION_RATES !< dim(nb_species) evaporation rate for a given species [s-1]. We sum all
   !! the processes that are not time dependent.
   real(double_precision), allocatable, dimension(:) :: EVAPORATION_RATES_TEMPO !< dim(nb_species) evaporation rate.Here we add to EVAPORATION_RATES
   !! the time dependent processes.
   real(double_precision), allocatable, dimension(:) :: BINDING_ENERGY !< dim(nb_species) [K] Binding energy of a species to the surface (specific to each species). Parameter read in the file surface_parameters.in
   real(double_precision), allocatable, dimension(:) :: DIFFUSION_BARRIER !< dim(nb_species) [K] Potential energy barrier between adjacent surface potential energy wells.
   !! It is usually a fraction of the binding energy. This parameter is used to compute the rate for thermal hopping and the diffusion
   !! by quantum tunneling using Hasegawa’s formalism. Parameter read in the file surface_parameters.in for some species and computed
   !! in the model for the others. (specific of each species)
   real(double_precision), allocatable, dimension(:) :: FORMATION_ENTHALPY !< dim(nb_species) Enthalpy of formation of the species
   !! (read in kcal/mol in the file surface_parameters.in and then converted into Kelvin/reaction via DHFSUM)
   real(double_precision), allocatable, dimension(:) :: VIBRATION_FREQUENCY !< dim(nb_species) Characteristic vibration frequency [s-1] of the adsorbed species  as from a harmonic oscillator hypothesis (Hasegawa & Herbst 1992)
   real(double_precision), allocatable, dimension(:) :: ACC_RATES_PREFACTOR !< dim(nb_species) Interim calculation variable for ACCRETION_RATES
   !! that contain cross section, probability and constant needed for thermal motion
   real(double_precision), allocatable, dimension(:) :: TUNNELING_RATE_TYPE_2 !< dim(nb_species) Quantum tunneling diffusion rate [s-1] (Hasegawa & Herbst 1992) VIBRATION_FREQUENCY / nb_sites_per_grain.EXP(-2.DIFFUSION_BARRIER_THICKNESS / HBAR.(2.AMU.SMA.BOLTZ.EB)^1/2)
   real(double_precision), allocatable, dimension(:) :: TUNNELING_RATE_TYPE_2_H !< dim(nb_species) Mass set to 1 (reaction 21)
   integer, allocatable, dimension(:) :: SPECIES_CHARGE !< dim(nb_species) !< electric charge [in e-] for each species, 0 if neutral, positive or negative if ions.

   ! Arrays about reactions
   character(len=11), allocatable, dimension(:, :) :: REACTION_COMPOUNDS_NAMES !< dim(MAX_COMPOUNDS,nb_reactions). Empty string means no species
   integer, allocatable, dimension(:, :) :: REACTION_COMPOUNDS_ID !< dim(MAX_COMPOUNDS, nb_reactions) for all reactions,
   !! list for reactants (first 3) and products (last 5). "nb_species+1" means no species
   real(double_precision), allocatable, dimension(:) :: branching_ratio !< dim(nb_reactions) Branching ratio of each reaction
   real(double_precision), allocatable, dimension(:) :: EVFRAC_0 !< dim(nb_reactions) Evaporation fraction for chemical desorption Garrod et al. formalism
   real(double_precision), allocatable, dimension(:) :: EVFRAC_CD1 !< dim(nb_reactions) Evaporation fraction for chemical desorption Garrod et al. formalism
   real(double_precision), allocatable, dimension(:) :: EVFRAC_CD2_bare !< dim(nb_reactions) Evaporation fraction for chemical desorption Minissale et al. formalism for bare grains
   real(double_precision), allocatable, dimension(:) :: EVFRAC_CD2_water !< dim(nb_reactions) Evaporation fraction for chemical desorption Minissale et al. formalism for water grains
   real(double_precision), allocatable, dimension(:) :: EVFRAC_CD3 !< dim(nb_reactions) Evaporation fraction for chemical desorption Fredon et al. formalism 1 product
   real(double_precision), allocatable, dimension(:) :: RATE_A !< dim(nb_reactions) Coefficient used to compute the reaction rate. Formula (and unit) is different in function of the reaction type.
   real(double_precision), allocatable, dimension(:) :: RATE_B !< dim(nb_reactions) Coefficient used to compute the reaction rate. Formula (and unit) is different in function of the reaction type.
   real(double_precision), allocatable, dimension(:) :: RATE_C !< dim(nb_reactions) Coefficient used to compute the reaction rate. Formula (and unit) is different in function of the reaction type.
   real(double_precision), allocatable, dimension(:) :: RATE_D !< dim(nb_reactions) Coefficient used to compute the reaction rate. Formula (and unit) is different in function of the reaction type.
   real(double_precision), allocatable, dimension(:) :: reaction_rates !< dim(nb_reactions) reaction rate [unit depend on the reaction]
   real(double_precision), allocatable, dimension(:, :) :: reaction_rates_1D !< dim(nb_reactions, spatial_resolution) reaction rate for all spatial point at one time step [unit depend on the reaction]
   real(double_precision), allocatable, dimension(:) :: REACTION_TMIN !< dim(nb_reactions) min temperature boundary of each reactions [K]
   real(double_precision), allocatable, dimension(:) :: REACTION_TMAX !< dim(nb_reactions) max temperature boundary of each reactions [K]
   real(double_precision), allocatable, dimension(:) :: SURF_REACT_PROBA !< dim(nb_reactions) probability for the surface reactions to
  !! happen upon an encounter. The probability is unity for exothermic reactions without activation energy and has to be computed
  !! otherwise. See equation 6 from Hasewaga, Herbst & Leung (1992).
   real(double_precision), allocatable, dimension(:) :: SURF_REACT_PROBA_H !< dim(nb_reactions) Mass set to 1 (reaction 21)

   integer, allocatable, dimension(:) :: REACTION_TYPE !< dim(nb_reactions) For each reaction, what is its type (cosmic ray evaporation, etc...)
   integer, allocatable, dimension(:) :: RATE_FORMULA !< dim(nb_reactions) The index tracing the formula used for each specific
   !! reaction, defining its reaction rates in function of temperature and abundances.
   integer, allocatable, dimension(:) :: REACTION_ID !< dim(nb_reactions) index of the reactions (one of the columns of the concerned file,
   !! declaring a given number for each reaction, like a hashtag. Some reactions may have the same ID though, when different
   !! temperature regimes are defined for instance

   ! variables for non-diffusive chemistry from Jin & Garrod 2020
   real(double_precision), allocatable, dimension(:) :: barr_nodiff !< dim(nb_reactions) This factor is computed for the
   ! non-diffusive chemistry. It is a complicated term that includes the probability of surface reaction
   ! and the branching ratio.
   real(double_precision), allocatable, dimension(:) :: tab_nodiff !< dim(nb_reactions) parameter tAB (equation 7 of the paper) to compute the non-diffusive chemistry
   real(double_precision), allocatable, dimension(:) :: Rcomp_1 !< dim(nb_reactions) This is the completion rate for reactant 1
   real(double_precision), allocatable, dimension(:) :: Rcomp_2 !< dim(nb_reactions) This is the completion rate for reactant 2
   real(double_precision), allocatable, dimension(:, :, :) :: RATE_APP_prop !< dim(2,7,nb_reactions) This is the partial rate of appearance
   ! of the species reactings and produced for each reaction of non-diffusive chemistry. Used for the jacobian.
   real(double_precision), allocatable, dimension(:) :: RATE_APP !< dim(nb_species) This is the total appearance rate of each species

   ! Specific variables for first or second reactant of each reactions
   integer, allocatable, dimension(:) :: reactant_1_idx !< dim(nb_reactions) Index of the first reactant species involved in the reaction
   integer, allocatable, dimension(:) :: reactant_2_idx !< dim(nb_reactions) Index of the second reactant species involved in the reaction
   real(double_precision), allocatable, dimension(:) :: DIFFUSION_RATE_1 !< dim(nb_reactions) [s-1] Diffusion rates used to compute the
   !! grain reaction rate for reactant 1. It is equal to either the diffusion rate by thermal hopping or the diffusion rate by quantum
   !! tunneling.
   real(double_precision), allocatable, dimension(:) :: DIFFUSION_RATE_2 !< dim(nb_reactions) [s-1] Diffusion rates used to compute the
   !! grain reaction rate for reactant 2. It is equal to either the diffusion rate by thermal hopping or the diffusion rate by quantum
   !! tunneling.
   real(double_precision), allocatable, dimension(:) :: EVAP_OVER_ACC_RATIO_1 !< dim(nb_reactions) EVAPORATION_RATES/ACCRETION_RATES
   !! for reactant 1. This parameter is used in the modified rate subroutine.
   real(double_precision), allocatable, dimension(:) :: EVAP_OVER_ACC_RATIO_2 !< dim(nb_reactions) EVAPORATION_RATES/ACCRETION_RATES
   !! for reactant 2. This parameter is used in the modified rate subroutine.

   real(double_precision) :: initial_dtg_mass_ratio !< [no unit] initial dust to gas mass ratio
   real(double_precision) :: GTODN !< Gas to dust number ratio. 1/GTODN is equivalent to the grain abundance [no unit]
   real(double_precision) :: AV_NH_ratio !< Extinction over total hydrogen column density [mag/cm-2]
   real(double_precision) :: grain_radius !< Grain radius [cm]
   real(double_precision) :: GRAIN_DENSITY !< grain density [g/cm^3]
   real(double_precision) :: sticking_coeff_neutral !< sticking coefficient for neutral  species on grain surface [no unit]
   real(double_precision) :: sticking_coeff_positive !< sticking coefficient for positive species on grain surface [no unit]
   real(double_precision) :: sticking_coeff_negative !< sticking coefficient for negative species on grain surface [no unit]
   real(double_precision) :: MINIMUM_INITIAL_ABUNDANCE !< minimum value of the abundance (relative to H) [number ratio]
   real(double_precision) :: initial_gas_density !< [part/cm^3] initial gas density of the structure
   real(double_precision) :: initial_gas_temperature !< initial gas temperature [K], simulation parameter
   real(double_precision) :: initial_dust_temperature !< initial dust temperature [K], simulation parameter
   real(double_precision) :: INITIAL_VISUAL_EXTINCTION !< initial visual extinction [mag]
   real(double_precision) :: INITIAL_CR_IONISATION_RATE !< cosmic ray ionisation rate [s-1]
   real(double_precision) :: UV_FLUX !< Scale factor for the UV flux, in unit of the reference flux (1.=nominal)
   real(double_precision) :: DIFFUSION_BARRIER_THICKNESS !< [cm] thickness of the barrier that a surface species need to cross while
   !! undergoing quantum tunneling to diffuse from one surface site to another. This is used in the formalism by Hasegawa et al. (1992)
   !! , see equation 10 of their paper (parameter a).
   real(double_precision) :: SURFACE_SITE_DENSITY !< density of sites at the surface of each grain [cm-2]
   real(double_precision) :: nb_sites_per_grain !< Number of site per grain (site density * surface of the grain)
   real(double_precision) :: CHEMICAL_BARRIER_THICKNESS !< [cm] Parameter used to compute the probability for a surface reaction with
   !! activation energy to occur through quantum tunneling. This is the thickness of the energy barrier. See equation 6 from
   !! Hasegawa et al. (1992).
   real(double_precision) :: CR_PEAK_GRAIN_TEMP !< Peak grain temperature when struck by a cosmic ray [K]
   real(double_precision) :: CR_PEAK_DURATION !< Peak duration [s] of CR_PEAK_GRAIN_TEMP
   real(double_precision) :: FE_IONISATION_RATE !< (cosmic) Fe-ion--grain encounter [s-1 grain-1] (for 0.1 micron grain)
   !! For cosmic photo desorptions, only Fe-ions are efficient to heat grains.
   real(double_precision) :: DIFF_BINDING_RATIO_SURF !< [no unit] Ratio used to compute the DIFFUSION_BARRIER from the BINDING_ENERGY if not known for surface species
   real(double_precision) :: DIFF_BINDING_RATIO_MANT !< [no unit] Ratio used to compute the DIFFUSION_BARRIER from the BINDING_ENERGY if not known for mantle species
   real(double_precision) :: START_TIME !< Start time of the simulation [s]
   real(double_precision) :: STOP_TIME !< Stop time of the simulation [s]
   real(double_precision) :: current_time !< Global current time of the simulation [s]
   real(double_precision) :: VIB_TO_DISSIP_FREQ_RATIO !< [no unit] For the RRK (Rice Ramsperger-Kessel) desorption mechanism. Ratio of the vibration
   !! frequency (proper energy of a species when it is created on a grain) to the dissipation frequency (energy needed by the
   !! molecule to be evaporated from the grain surface). This ratio help to determine if a species evaporate after its formation
   !! on the grain surface. Since the dissipation frequency is usually unknown, this ratio is a free parameter. A common value is 1%.
   real(double_precision) :: fraction_enthalpy1 ! Fraction of the enthalpy of reaction transferred to the product in case of 1 product for the chemical evaporation of Fredon et al.
   real(double_precision) :: fraction_enthalpy2 ! Fraction of the enthalpy of reaction transferred to the product in case of 2 products for the chemical evaporation of Fredon et al.

   ! 1D variables
   integer :: spatial_resolution = 1 !< sample in 1D dimension for the physical structure. If 1, then we are in 0D, else, we are in 1D
   real(double_precision) :: grid_max_edge !< [AU] Maximum distance in 1D. We assume the minimum distance is always 0 AU
   real(double_precision) :: grid_cell_size !< [cm] Grid cell size, or separation between two consecutive 1D points
   real(double_precision), dimension(:), allocatable :: grid_sample !< dim(spatial_resolution) 1D sampling [cm] Must be linearly and equally spaced because of how the diffusion is treated.
   real(double_precision), dimension(:), allocatable :: gas_temperature !< dim(spatial_resolution) current gas temperature [K]
   real(double_precision), dimension(:), allocatable :: visual_extinction !< dim(spatial_resolution) visual extinction [mag] of the molecular cloud (or other astronomical object).
   !! It's the magnitude attenuation, difference from the absolute magnitude of the object and its apparent magnitude
   real(double_precision), dimension(:), allocatable :: dust_temperature !< dim(spatial_resolution) current dust temperature [K]
   real(double_precision), dimension(:), allocatable :: tmp_grain_temperature !< Grain temperature [K]
   real(double_precision), dimension(:), allocatable :: H_number_density !< dim(spatial_resolution) [part/cm^3] Total H number density (both H and H2), representing the total gas density
   real(double_precision), dimension(:), allocatable :: GTODN_1D !< dim(spatial_resolution) [no unit] Gas to dust density number ratio read in the 1D_static.dat file, mostly for disk application
   real(double_precision), dimension(:), allocatable :: AV_NH_1D !< dim(spatial_resolution) [??] conversion factor of AV to NH read the 1D_static.dat file, mostly for disk application (depends on the gas-to-dust mass ratio and the grain sizes)
   real(double_precision), dimension(:), allocatable :: grain_radius_1D !< dim(spatial_resolution) [cm] grain sizes in 1D read the 1D_static.dat file, mostly for disk application (depends on the gas-to-dust mass ratio and the grain sizes)
   real(double_precision), dimension(:), allocatable :: NH_z !< dim(spatial_resolution) [cm^-2] H2 column density for a 1D case
   real(double_precision), dimension(:), allocatable :: NH2_z !< dim(spatial_resolution) [cm^-2] H2 column density for a 1D case
   real(double_precision), dimension(:), allocatable :: NCO_z !< dim(spatial_resolution) [cm^-2] CO column density for a 1D case
   real(double_precision), dimension(:), allocatable :: NN2_z !< dim(spatial_resolution) [cm^-2] H2 column density for a 1D case
   real(double_precision), dimension(:), allocatable :: CR_IONISATION_RATE_1D !< cosmic ray ionisation rate [s-1] < dim(spatial_resolution)

   integer, parameter :: MAX_NUMBER_REACTION_TYPE = 100 !< Max number of various reaction type
   ! The following arrays start at 0 because the index correspond to the reaction type as indexed elsewhere, and there is a type 0 for reactions.
   integer, dimension(0:MAX_NUMBER_REACTION_TYPE - 1) :: type_id_start !< list of id start for each reaction type given their type number
   integer, dimension(0:MAX_NUMBER_REACTION_TYPE - 1) :: type_id_stop !< list of id stop for each reaction type given their type number

   character(len=80) :: GRAIN_TEMPERATURE_TYPE = 'fixed' !< ('gas', 'computed', 'table_evolv', 'table_1D', 'fixed') How the grain temperature is computed in the code
   procedure(get_grain_temperature_interface), pointer :: get_grain_temperature !< Pointer toward the routine that will calculate grain temperature

   abstract interface
      subroutine get_grain_temperature_interface(space, time, gas_temperature, av, uv_factor, grain_temperature)
         import

         implicit none(type, external)

         ! Inputs
         integer, intent(in) :: space !<[in] current spatial point in 1D
         real(double_precision), intent(in) :: time !<[in] current time of the simulation [s]
         real(double_precision), intent(in) :: gas_temperature !<[in] gas temperature [K]
         real(double_precision), intent(in) :: av !<[in] visual extinction [mag]
         real(double_precision), intent(in) :: uv_factor !< Scale factor for the UV flux, in unit of the reference flux

         ! Outputs
         real(double_precision), intent(out) :: grain_temperature !<[out] grain temperature [K]
         !------------------------------------------------------------------------------

      end subroutine get_grain_temperature_interface
   end interface

   integer :: is_3_phase !< Flag for 3 phase model. 1:Activated, 0:2 phase model
   integer :: IS_TEST = 1 !< 1:True, 0:False. To thoroughly test reactions and stuff before running the code. This can take a few seconds
   !! so you might switch it off when running several simulations with the exact same chemical network.
   integer :: is_dust_1D !< ! Reading the grain abundance and the NH/AV factor in the 1D_static.dat file (mostly for disks)
   integer :: IS_GRAIN_REACTIONS !< Accretion, grain surface reactions
   integer :: IS_H2_ADHOC_FORM !< Ad hoc formation of H2 on grain surfaces (1=activated)
   integer :: GRAIN_TUNNELING_DIFFUSION !< How grain tunneling diffusion is handled
   integer :: CONSERVATION_TYPE !< 0=only e- conserved; 1=elem #1 conserved, 2=elem #1 & #2, etc
   integer :: is_absorption_h2 !< H2 self-shielding from Lee & Herbst (1996) (1=activated)
   integer :: is_absorption_co !< CO self-shielding. (1: Lee & Herbst (1996), 2: Visser et al. (2009)
   integer :: is_absorption_n2 !< N2 self-shielding from Li et al. (2013) (1=activated)
   integer :: is_photodesorb !< photodesorption processes flag (deactivated = 0)
   integer :: is_radiolysis !< radiolysis processes processes flag (deactivated = 0)
   integer :: is_er_cir !< Eley-Rideal and complex induced reaction mechanisms flag (deactivated = 0)
   integer :: is_reac_diff = 1 !< Flag for the reaction-diffusion competition
   integer :: is_chem_des !< Flag for chemical desorption (0: Garrod 2007, 1: Minissale et al. 2016, 2: Fredon et al. 2018)
   integer :: is_compute_zeta !< Flag for Computation of zeta using equations 6 and 7 of Wakelam et al. (2021) (1=activated)
   integer :: is_nondiffusive_chem !<Flag for non-diffusive chemistry (0: none, 1: Jin & Garrod 2020, 2: Shingledecker et al. 2019)

   ! About IS_STRUCTURE_EVOLUTION, describing the evolution of the physical structure properties with time
   integer :: IS_STRUCTURE_EVOLUTION = 0 !< if 1, physical structure properties evolve with time. They come from structure_evolution.dat file, containing
   !! {time [Myr], Av [mag], number density [part/cm3], gas temperature [K] and possibly grain temperature [K]} for the structure
   procedure(get_structure_properties_interface), pointer :: get_structure_properties

   abstract interface
      subroutine get_structure_properties_interface(time, Av, density, gas_temperature, zeta)
         import

         implicit none(type, external)

         ! Inputs
         real(double_precision), intent(in) :: time !<[in] Current time of the simulation [s]

         ! Outputs
         real(double_precision), intent(out) :: Av !<[out] Visual extinction [mag]
         real(double_precision), intent(out) :: gas_temperature !<[out] gas temperature [K]
         real(double_precision), intent(out) :: density !<[out] gas density [part/cm^3]
         real(double_precision), intent(out) :: zeta !<[out] cosmic-ray ionisation rate [s-1]

      end subroutine get_structure_properties_interface
   end interface

   procedure(get_timestep_interface), pointer :: get_timestep !< Pointer that compute the next integration sub-step
   !! (within an output step) depending on the situation (1D or not, and the type of 1D)

   abstract interface
      subroutine get_timestep_interface(current_time, final_time, next_timestep)
         import

         implicit none(type, external)

         ! Inputs
         real(double_precision), intent(in) :: current_time !<[in] current time [s]
         real(double_precision), intent(in) :: final_time !<[in] Final output time of the current
         !! loop occurrence. The last sub-step must lead exactly to this time [s]

         ! Outputs
         real(double_precision), intent(out) :: next_timestep !<[out] The next integration sub timestep within an output integration step [s]

      end subroutine get_timestep_interface
   end interface

   character(len=80) :: STRUCTURE_TYPE = '0D' !< (0D, 1D_no_diff)
   procedure(struc_diffusion_interface), pointer :: structure_diffusion !< Pointer that diffuse the structure
   !! (mainly abundances) for a given timestep

   abstract interface
      subroutine struc_diffusion_interface(timestep, temp_abundances)
         import

         implicit none(type, external)

         ! Inputs
         real(double_precision), intent(in) :: timestep !<[in] timestep for the diffusion process [s]

         ! Inputs/Outputs
         real(double_precision), dimension(:, :), intent(inout) :: temp_abundances !<[in,out] dim(nb_species, spatial_resolution)
         !! The abundances for all species, and
         !! all 1D mesh points (relative to H) [number ratio]

      end subroutine struc_diffusion_interface
   end interface

   ! About the optimization so that, for each species, we only check the reactions we know the species is involved.
   integer :: max_reactions_same_species !< Maximum number of reactions in which any species will be involved. Used to set the array 'relevant_reactions'
   integer, dimension(:, :), allocatable :: relevant_reactions !< dim(max_reactions_same_species, nb_species) For each species, store the list of reactions involving the species.
   !! When 0 are encountered for a given species, this means that no more reactions involve it. dimensions : (max_reactions_same_species, nb_species)
   integer, dimension(:), allocatable :: nb_reactions_using_species !< dim(nb_species) For each species, the number of reactions in which it is used

   ! For LSODES
   integer :: lrw !< declared length of RWORK (in user dimension).
   integer :: liw !< declared length of IWORK (in user dimension).
   integer, dimension(:), allocatable :: IWORK !< dim(liw) integer work array of length at least 30.
   real(double_precision), dimension(:), allocatable :: RWORK !< dim(lrw) real work array of length at least:
   !!\n             20 + 16*NEQ            for MF = 10,
   !!\n             20 + (2 + 1./LENRAT)*NNZ + (11 + 9./LENRAT)*NEQ
   !!\n                                    for MF = 121 or 222,
   !!\n          where:
   !!\n          NNZ    = the number of nonzero elements in the sparse
   !!\n                   Jacobian (if this is unknown, use an estimate), and
   !!\n          LENRAT = the real to integer wordlength ratio (usually 1 in
   !!\n                   single precision and 2 in double precision).
   !!\n          In any case, the required size of RWORK cannot generally
   !!\n          be predicted in advance if MF = 121 or 222, and the value
   !!\n          above is a rough estimate of a crude lower bound.  Some
   !!\n          experimentation with this size may be necessary.
   !!\n          (When known, the correct required length is an optional
   !!\n          output, available in IWORK(17).)
   integer :: nb_nonzeros_values !< number of non-zeros values in the jacobian. This is useful for ODEPACK, to increase speed

   ! 1D variables
   real(double_precision) :: NCO ! column density [cm-2] (for the self shielding)
   real(double_precision) :: NH2 ! column density [cm-2] (for the self shielding)
   real(double_precision) :: NH ! column density [cm-2] (for the self shielding)
   real(double_precision) :: NN2 ! column density [cm-2] (for the self shielding)

   logical :: first_step_done = .false. !< do we have currently done the first step of the integrator ?
   integer :: NB_OUTPUTS !< Total number of outputs in the simulation
   character(len=80) :: OUTPUT_TYPE !< Type of output times sampling. linear, log
   !! linear: Output times are linearly spaced\n
   !! log   : Outputs times are log-spaced
   !! Ignored in the case of time evolving physical structure.

   ! Variables to be used by routines to access 'actual' values of different physical properties.
   !! This might be not very clear but the thing is : get_temporal_derivatives and get_jacobian have fixed input/output because they are
   !! joined as external routines in dlsodes. We can't modify and add inputs in these routines unless we change routines in the ODEPACK
   !! module (which is obviously not possible). Thus, we must access these values as global variable, even if this imply changing these
   !! values inside a loop, which is not a proper thing to do in normal, correctly written code.
   real(double_precision) :: actual_gas_temp !< Gas temperature [K]
   real(double_precision) :: actual_dust_temp !< Dust temperature [K]
   real(double_precision) :: actual_av !< Visual extinction [mag]
   real(double_precision) :: actual_gas_density !< Gas density [part/cm^3]
   real(double_precision) :: actual_zeta !< cosmic-ray ioniozation rate (s-1)

contains

   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   !> @author
   !> Christophe Cossou
   !
   !> @date 2014
   !
   ! DESCRIPTION:
   !> @brief Routine to determine array sizes, namely number of reactions,
   !! of species, for gas, grain and in total.
   !! some global size are set (nb_species_for_gas, nb_gas_phase_reactions, nb_species_for_gas, nb_surface_reactions, nb_species, nb_reactions)\n
   !! This routine prepare allocation of global dynamical arrays
   !
   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   subroutine get_array_sizes()
      use utilities, only: get_linenumber

      ! We get the number of reactions and species
      call get_linenumber(filename=network_filenames%gas_species, nb_lines=nb_species_for_gas)
      call get_linenumber(filename=network_filenames%gas_reactions, nb_lines=nb_gas_phase_reactions)

      call get_linenumber(filename=network_filenames%grain_species, nb_lines=nb_species_for_grain)
      call get_linenumber(filename=network_filenames%grain_reactions, nb_lines=nb_surface_reactions)

      nb_species = nb_species_for_gas + nb_species_for_grain ! The total number of species, sum of species in gas and grain
      nb_reactions = nb_gas_phase_reactions + nb_surface_reactions ! The total number of reactions, sum of species in gas and grain

   end subroutine get_array_sizes

   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   !> @author
   !> Christophe Cossou
   !
   !> @date 2014
   !
   ! DESCRIPTION:
   !> @brief Routine that allocate global arrays once their sizes are set
   !
   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   subroutine initialize_global_arrays()

      ! Arrays associated with species
      allocate (species_name(nb_species))
      species_name(1:nb_species) = ''

      allocate (abundances(nb_species, spatial_resolution))
      abundances(1:nb_species, 1:spatial_resolution) = 0.0d0

      allocate (elemental_abundance_s(NB_PRIME_ELEMENTS, spatial_resolution))
      elemental_abundance_s(1:NB_PRIME_ELEMENTS, 1:spatial_resolution) = 0.0d0

      allocate (SPECIES_MASS(nb_species))
      SPECIES_MASS(1:nb_species) = 0.0d0

      allocate (STICK_SPEC(nb_species))
      STICK_SPEC(1:nb_species) = 0.0d0

      allocate (THERMAL_HOPING_RATE(nb_species))
      THERMAL_HOPING_RATE(1:nb_species) = 0.0d0

      allocate (ACCRETION_RATES(nb_species))
      ACCRETION_RATES(1:nb_species) = 0.0d0

      allocate (EVAPORATION_RATES(nb_species))
      EVAPORATION_RATES(1:nb_species) = 0.0d0

      allocate (EVAPORATION_RATES_TEMPO(nb_species))
      EVAPORATION_RATES_TEMPO(1:nb_species) = 0.0d0

      allocate (BINDING_ENERGY(nb_species))
      BINDING_ENERGY(1:nb_species) = 0.0d0

      allocate (DIFFUSION_BARRIER(nb_species))
      DIFFUSION_BARRIER(1:nb_species) = 0.0d0

      allocate (FORMATION_ENTHALPY(nb_species))
      FORMATION_ENTHALPY(1:nb_species) = 0.0d0

      allocate (VIBRATION_FREQUENCY(nb_species))
      VIBRATION_FREQUENCY(1:nb_species) = 0.0d0

      allocate (ACC_RATES_PREFACTOR(nb_species))
      ACC_RATES_PREFACTOR(1:nb_species) = 0.0d0

      allocate (TUNNELING_RATE_TYPE_2(nb_species))
      TUNNELING_RATE_TYPE_2(1:nb_species) = 0.0d0

      allocate (TUNNELING_RATE_TYPE_2_H(nb_species))
      TUNNELING_RATE_TYPE_2_H(1:nb_species) = 0.0d0

      allocate (SPECIES_CHARGE(nb_species))
      SPECIES_CHARGE(1:nb_species) = 0

      allocate (nb_reactions_using_species(nb_species))
      nb_reactions_using_species(1:nb_species) = 0

      ! Variables associated with reactions
      allocate (branching_ratio(nb_reactions))
      branching_ratio(1:nb_reactions) = 0.0d0

      allocate (EVFRAC_0(nb_reactions))
      EVFRAC_0(1:nb_reactions) = 0.0d0

      allocate (EVFRAC_CD1(nb_reactions))
      EVFRAC_CD1(1:nb_reactions) = 0.0d0

      allocate (EVFRAC_CD2_bare(nb_reactions))
      EVFRAC_CD2_bare(1:nb_reactions) = 0.0d0

      allocate (EVFRAC_CD2_water(nb_reactions))
      EVFRAC_CD2_water(1:nb_reactions) = 0.0d0

      allocate (EVFRAC_CD3(nb_reactions))
      EVFRAC_CD3(1:nb_reactions) = 0.0d0

      allocate (RATE_A(nb_reactions))
      RATE_A(1:nb_reactions) = 0.0d0

      allocate (RATE_B(nb_reactions))
      RATE_B(1:nb_reactions) = 0.0d0

      allocate (RATE_C(nb_reactions))
      RATE_C(1:nb_reactions) = 0.0d0

      if (behavior_flags%enable_rate_d .eqv. .true.) then
         allocate (RATE_D(nb_reactions))
         RATE_D(1:nb_reactions) = 0.0d0
      end if

      allocate (reaction_rates(nb_reactions))
      reaction_rates(1:nb_reactions) = 0.0d0

      allocate (reaction_rates_1D(nb_reactions, spatial_resolution))
      reaction_rates_1D(1:nb_reactions, 1:spatial_resolution) = 0.0d0

      allocate (barr_nodiff(nb_reactions))
      barr_nodiff(1:nb_reactions) = 0.0d0

      allocate (tab_nodiff(nb_reactions))
      tab_nodiff(1:nb_reactions) = 0.0d0

      allocate (Rcomp_1(nb_reactions))
      Rcomp_1(1:nb_reactions) = 0.0d0

      allocate (Rcomp_2(nb_reactions))
      Rcomp_2(1:nb_reactions) = 0.0d0

      allocate (RATE_APP_prop(2, 7, nb_reactions))
      RATE_APP_prop(1:2, 1:7, 1:nb_reactions) = 0.0D0

      allocate (RATE_APP(nb_species))
      RATE_APP(1:nb_species) = 0.0D0

      allocate (DIFFUSION_RATE_1(nb_reactions))
      DIFFUSION_RATE_1(1:nb_reactions) = 0.0d0

      allocate (DIFFUSION_RATE_2(nb_reactions))
      DIFFUSION_RATE_2(1:nb_reactions) = 0.0d0

      allocate (EVAP_OVER_ACC_RATIO_1(nb_reactions))
      EVAP_OVER_ACC_RATIO_1(1:nb_reactions) = 0.0d0

      allocate (EVAP_OVER_ACC_RATIO_2(nb_reactions))
      EVAP_OVER_ACC_RATIO_2(1:nb_reactions) = 0.0d0

      allocate (REACTION_TMIN(nb_reactions))
      REACTION_TMIN(1:nb_reactions) = 0.0d0

      allocate (REACTION_TMAX(nb_reactions))
      REACTION_TMAX(1:nb_reactions) = 0.0d0

      allocate (SURF_REACT_PROBA(nb_reactions))
      SURF_REACT_PROBA(1:nb_reactions) = 0.0d0

      allocate (SURF_REACT_PROBA_H(nb_reactions))
      SURF_REACT_PROBA_H(1:nb_reactions) = 0.0d0

      allocate (REACTION_TYPE(nb_reactions))
      REACTION_TYPE(1:nb_reactions) = 0

      allocate (reactant_1_idx(nb_reactions))
      reactant_1_idx(1:nb_reactions) = 0

      allocate (reactant_2_idx(nb_reactions))
      reactant_2_idx(1:nb_reactions) = 0

      allocate (RATE_FORMULA(nb_reactions))
      RATE_FORMULA(1:nb_reactions) = 0

      allocate (REACTION_ID(nb_reactions))
      REACTION_ID(1:nb_reactions) = 0

      allocate (REACTION_COMPOUNDS_ID(MAX_COMPOUNDS, nb_reactions))
      REACTION_COMPOUNDS_ID(1:MAX_COMPOUNDS, 1:nb_reactions) = 0

      allocate (REACTION_COMPOUNDS_NAMES(MAX_COMPOUNDS, nb_reactions))
      REACTION_COMPOUNDS_NAMES(1:MAX_COMPOUNDS, 1:nb_reactions) = ''

      ! 1D arrays
      allocate (grid_sample(spatial_resolution))
      grid_sample(1:spatial_resolution) = 0.0d0

      allocate (gas_temperature(spatial_resolution))
      gas_temperature(1:spatial_resolution) = 0.0d0

      allocate (visual_extinction(spatial_resolution))
      visual_extinction(1:spatial_resolution) = 0.0d0

      allocate (dust_temperature(spatial_resolution))
      dust_temperature(1:spatial_resolution) = 0.0d0

      allocate (H_number_density(spatial_resolution))
      H_number_density(1:spatial_resolution) = 0.0d0

      allocate (CR_IONISATION_RATE_1D(spatial_resolution))
      CR_IONISATION_RATE_1D(1:spatial_resolution) = 0.0d0

      allocate (GTODN_1D(spatial_resolution))
      GTODN_1D(1:spatial_resolution) = 0.0d0

      allocate (AV_NH_1D(spatial_resolution))
      AV_NH_1D(1:spatial_resolution) = 0.0d0

      allocate (grain_radius_1D(spatial_resolution))
      grain_radius_1D(1:spatial_resolution) = 0.0d0

      allocate (NH_z(spatial_resolution))
      NH_z(1:spatial_resolution) = 0.0d0

      allocate (NH2_z(spatial_resolution))
      NH2_z(1:spatial_resolution) = 0.0d0

      allocate (NN2_z(spatial_resolution))
      NN2_z(1:spatial_resolution) = 0.0d0

      allocate (NCO_z(spatial_resolution))
      NCO_z(1:spatial_resolution) = 0.0d0

      ! Prime elements
      allocate (INITIAL_ELEMENTAL_ABUNDANCE(NB_PRIME_ELEMENTS))
      INITIAL_ELEMENTAL_ABUNDANCE(1:NB_PRIME_ELEMENTS) = 0.0d0

      allocate (PRIME_ELEMENT_IDX(NB_PRIME_ELEMENTS))
      PRIME_ELEMENT_IDX(1:NB_PRIME_ELEMENTS) = 0

      allocate (species_composition(NB_PRIME_ELEMENTS, nb_species))
      species_composition(1:NB_PRIME_ELEMENTS, nb_species) = 0

   end subroutine initialize_global_arrays

   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   !> @author
   !> Christophe Cossou
   !
   !> @date 2014
   !
   ! DESCRIPTION:
   !> @brief From the label of each species, determine if this is a gas
   !! phase or a surface species. Set the values of nb_gaseous_species and
   !! nb_surface_species global parameters that count the total number of species
   !! in each category.
   !
   !%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   subroutine get_gas_surface_species()

      ! Locals
      integer :: i

      ! We retrieve the total number of gas and surface species (not the ones that are involved in reactions, but the actual position of the species)
      nb_gaseous_species = 0
      nb_surface_species = 0
      do i = 1, nb_species
         if ((species_name(i) (1:1) == 'J') .or. (species_name(i) (1:1) == 'K')) then
            nb_surface_species = nb_surface_species + 1
         else
            nb_gaseous_species = nb_gaseous_species + 1
         end if
      end do

   end subroutine get_gas_surface_species

end module global_variables
