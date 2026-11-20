module ode_solver_chemistry
   implicit none(type, external)
   public
contains
   subroutine chemistry_type_14_21(J, SURF_REACT_PROBA_14_21, TUNNELING_RATE_14_21, SUMLAY, sumlaymant)
      !< Treat reaction of type 14 or 21, Set `SURF_REACT_PROBA` to 14: `SURF_REACT_PROBA` or 21: `SURF_REACT_PROBA_H`

      use global_variables
      integer, intent(in) :: J
      real(double_precision), dimension(:), intent(in) :: SURF_REACT_PROBA_14_21
      real(double_precision), dimension(:), intent(in) :: TUNNELING_RATE_14_21
      real(double_precision), intent(in) :: SUMLAY !< Total number of layers on the grain surface
      real(double_precision), intent(in) :: sumlaymant !< Number of monolayers in the mantle

      real(double_precision) :: ACTIV !< [no unit] ratio between the energy barrier (in K) and the temperature of the grain
      real(double_precision) :: BARR !< Probability to cross the barrier (interim calculation variable) TODO unit?
      real(double_precision) :: DIFF !< TODO description/units ???
      real(double_precision) :: PROBH2H2 ! probability for the encounter desorption process.

      integer :: IMOD1 !< modify rate flag for reactant 1
      integer :: IMOD2 !< modify rate flag for reactant 2

      real(double_precision) :: tunneling_rate
      real(double_precision) :: prob_reac, prob_deso, prob_diff

      ! These are used to identify if the reactants are H or H2
      IMOD1 = 0 ! FOR MODIFIED RATES
      IMOD2 = 0 ! FOR MODIFIED RATES

      !!!!!
      ! Calculation of the reactant diffusion rates
      !!!!!

      ! --------- Thermal hopping diffusion method
      ! Computation of the diffusion rates of the two reactants
      DIFFUSION_RATE_1(J) = THERMAL_HOPING_RATE(reactant_1_idx(J))
      DIFFUSION_RATE_2(J) = THERMAL_HOPING_RATE(reactant_2_idx(J))

      ! --------- Check for JH,JH2
      if ((REACTION_COMPOUNDS_NAMES(1, J) == YJH) .or. (REACTION_COMPOUNDS_NAMES(1, J) == YKH)) IMOD1 = 1
      if ((REACTION_COMPOUNDS_NAMES(1, J) == YJH2) .or. (REACTION_COMPOUNDS_NAMES(1, J) == YKH2)) IMOD1 = 2

      if ((REACTION_COMPOUNDS_NAMES(2, J) == YJH) .or. (REACTION_COMPOUNDS_NAMES(2, J) == YKH)) IMOD2 = 1
      if ((REACTION_COMPOUNDS_NAMES(2, J) == YJH2) .or. (REACTION_COMPOUNDS_NAMES(2, J) == YKH2)) IMOD2 = 2

      ! --------- If one the reactants is H, H2 we compute the diffusion
      ! rate by quantum tunneling. There are possibly two methods. See Reboussin et
      ! al 2014 for explanations on the formula of quantum tunneling. The quantum tunneling
      ! rate is used if larger than the thermal hopping.
      if (IMOD1 /= 0 .or. IMOD2 /= 0) then

         ! If GRAIN_TUNNELING_DIFFUSION is set to 1 in the parameters.in
         !  QM - Tunnelling for JH, JH2, KJ, KH2 only: use estimated width of
         ! lowest energy band (if it's faster than thermal)
         if (GRAIN_TUNNELING_DIFFUSION == 1) then
            ! Computation of tunneling rate for reactant 1.
            !TUNNELING_RATE_TYPE2 is computed in nautilus_main.f90
            tunneling_rate = TUNNELING_RATE_14_21(reactant_1_idx(J))/nb_sites_per_grain

            ! If the first reactant is H or H2 and the tunneling rate is larger than the thermal
            ! hopping rate then the diffusion rate is set to the tunneling rate
            if ((IMOD1 /= 0) .and. (tunneling_rate > DIFFUSION_RATE_1(J))) DIFFUSION_RATE_1(J) = tunneling_rate

            ! Computation of tunneling rate for reactant 2.
            !TUNNELING_RATE_TYPE2 is computed in nautilus_main.f90
            tunneling_rate = TUNNELING_RATE_14_21(reactant_2_idx(J))/nb_sites_per_grain
            ! If the second reactant is H or H2 and the tunneling rate is larger than the thermal
            ! hopping rate then the diffusion rate is set to the tunneling rate
            if ((IMOD2 /= 0) .and. (tunneling_rate > DIFFUSION_RATE_2(J))) DIFFUSION_RATE_2(J) = tunneling_rate
         end if

      end if

      ! If GRAIN_TUNNELING_DIFFUSION is set to 2 in the parameters.in
      ! QM - Tunnelling for all species - Done for J and K species
      if (GRAIN_TUNNELING_DIFFUSION == 2) then
         ! reactant 1
         tunneling_rate = TUNNELING_RATE_14_21(reactant_1_idx(J))/nb_sites_per_grain
         if (tunneling_rate > DIFFUSION_RATE_1(J)) DIFFUSION_RATE_1(J) = tunneling_rate

         !reactant 2
         tunneling_rate = TUNNELING_RATE_14_21(reactant_2_idx(J))/nb_sites_per_grain
         if (tunneling_rate > DIFFUSION_RATE_2(J)) DIFFUSION_RATE_2(J) = tunneling_rate
      end if

      !!!!
      ! Calculation of the surface activation barriers BARR
      ! The codes takes into account the quantum tunneling through the
      ! chemical energy barrier of surface reactions. See Hasegawa et al. 1992
      ! Do not confuse with the surface diffusion by quantum tunneling.
      !!!!
      BARR = 1.0d0

      ! Calculate activation energy barrier multiplier
      if (RATE_C(J) >= 1.0D-40) then
         ACTIV = RATE_C(J)/actual_dust_temp

         ! Choose fastest of classical or tunnelling though the chemical barrier
         if (ACTIV > SURF_REACT_PROBA_14_21(J)) ACTIV = SURF_REACT_PROBA_14_21(J)

         BARR = exp(-ACTIV)

         ! This barrier is modified if the competition between diffusion, reaction and
         ! evaporation is on. The parameter is_reac_diff is defined in parameters.in.
         if (is_reac_diff == 1) then
            prob_reac = max(VIBRATION_FREQUENCY(reactant_1_idx(J)), VIBRATION_FREQUENCY(reactant_2_idx(J)))*exp(-ACTIV)

            prob_deso = EVAPORATION_RATES_TEMPO(reactant_1_idx(J)) + EVAPORATION_RATES_TEMPO(reactant_2_idx(J))
            if (any(REACTION_COMPOUNDS_NAMES(:, j) (1:1) == 'K')) prob_deso = 0.0D+00

            prob_diff = (DIFFUSION_RATE_1(J) + DIFFUSION_RATE_2(J))*nb_sites_per_grain

            barr = prob_reac + prob_diff + prob_deso
            barr = prob_reac/barr
         end if
      end if

      ! TODO: to add or not to add
      ! >modify_specific_rates ??

      ! Sum of the diffusion rates of the two reactants
      DIFF = DIFFUSION_RATE_1(J) + DIFFUSION_RATE_2(J)

      ! Final Rate coefficient of the surface reactions
      ! BUG: remove branching_ratio when network store it in RATE_A
      reaction_rates(J) = RATE_A(J)*branching_ratio(J)*BARR*DIFF*GTODN/actual_gas_density

      ! Some modification of the rate probably from M. Ruaud
      ! If the number of mantle layer is > 1, we consider that t(diff) (the time required by a species to
      ! scan the entire grain sites) is given by the Number of sites on a layer time the number of layer time t(hop)
      if (any(REACTION_COMPOUNDS_NAMES(:, j) (1:1) == 'K') .and. sumlaymant > 1.0d0) then
         reaction_rates(J) = reaction_rates(J)/sumlaymant
      end if

      ! H2 formation by LH mechanism is turned off when the ad hoc formation of H2 is activated
      ! IS_H2_ADHOC_FORM is set in parameters.in
      if (IS_H2_ADHOC_FORM == 1) then
         if ((reaction_compounds_names(1, J) == YJH) .and. (reaction_compounds_names(2, J) == YJH)) then
            reaction_rates(J) = 0.0D+00
         end if
      end if

      ! "Encounter desorption" process for JH2 (Hincelin et al. 2014,A&A)
      ! The reaction JH2+JH2->JH2+H2 must be in the grain_reactions.in file to be accounted
      ! in practice the dominant processes are really the thermal hoping and thermal desorption of H2.
      if ((reaction_compounds_names(1, J) == YJH2) .and. (reaction_compounds_names(2, J) == YJH2)) then
         PROBH2H2 = EVAPORATION_RATES_TEMPO_H2/ &
                    (VIBRATION_FREQUENCY(reactant_1_idx(J)) &
                     *exp(-diff_binding_ratio_surf*ED_H2/actual_dust_temp)/nb_sites_per_grain + EVAPORATION_RATES_TEMPO_H2)
         reaction_rates(J) = reaction_rates(J)*PROBH2H2
      end if

      ! Changing the branching ratio by multiplying the original one by EVFRAC
      if (is_chem_des == 0) reaction_rates(J) = reaction_rates(J)*EVFRAC_0(J)
      if (is_chem_des == 1) reaction_rates(J) = reaction_rates(J)*EVFRAC_CD1(J)
      if ((is_chem_des == 2) .and. (SUMLAY <= 4.0D0)) reaction_rates(J) = reaction_rates(J)*EVFRAC_CD2_bare(J)
      if ((is_chem_des == 2) .and. (SUMLAY > 4.0D0)) reaction_rates(J) = reaction_rates(J)*EVFRAC_CD2_water(J)
      if ((is_chem_des == 3)) reaction_rates(J) = reaction_rates(J)*EVFRAC_CD3(J)
   end subroutine chemistry_type_14_21

end module ode_solver_chemistry
