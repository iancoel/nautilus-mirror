;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;IDL procedure to check all chemical files for Nautilus
;
; Tests that are done:
;
; test nb 1: check that all species in the gas-phase has an 
; equivalent in the grains J
; test nb 2: check that all J species have a K equivalent
; test nb 3: check that all J species have a binding energy (and only one)
; test nb 4: check that all K species have a binding energy (and only one)
; test nb 5: check that all species listed with ED exist
; test nb 6: check that all gas-phase species have an ITYPE 99
; test nb 7: check that all J species have ITYPE 15, 16, 17 or 18,
; 19 or 20, 66, 67
; test nb 8: check that all J species have ITYPE 40
; test nb 9: check that all J species have ITYPE 40
; test nb 10: check that all neutral gas species have a dissociation type 1 or 2 and 3
; test nb 11: check that all species from the activation barrier file exist
; test nb 12: check the balance (charges and elements) of reactions in the activation energy file
; test nb 13: check the balance (charges and elements) of reactions in the gas and grain reaction files
; test nb 14: check that all gas-phase reactions with CR, CRP or Photon have the right formula (2)
; test nb 15:
; check the T range for reactions with the same reactants and products
; check the inum for those reactions
; check that the reactions with the same inum have the same reactants and products
;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; files names
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

gas_species_file='gas_species_kida.uva.2015.in'
grain_species_file='grain_species_kida.uva.2015.in'
gas_reactions_file='gas_reactions_kida.uva.2015_corrected.in'
grain_reactions_file='grain_reactions_kida.uva.2015_corrected.in'
activation_file='activation_energies_kida.uva.2015.in'
surface_file='surface_parameters_kida.uva.2015.in'

nb_gas_species=489
nb_grain_species=473
nb_gas_reactions=7553
nb_grain_reactions=2913
nb_activations=58
nb_ED=458

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; definitions
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

gas_species=strarr(nb_gas_species)
gas_charge=intarr(nb_gas_species)
gas_elements=intarr(13,nb_gas_species)
grain_species=strarr(nb_grain_species)
grain_charge=intarr(nb_grain_species)
grain_elements=intarr(13,nb_grain_species)

gas_reactions=strarr(6,nb_gas_reactions)
grain_reactions=strarr(6,nb_grain_reactions)
rates_gas=dblarr(3,nb_gas_reactions)
rates_grain=dblarr(3,nb_grain_reactions)
itype_gas=intarr(nb_gas_reactions)
itype_grain=intarr(nb_grain_reactions)
Trange_gas=dblarr(2,nb_gas_reactions)
Trange_grain=dblarr(2,nb_grain_reactions)
Formula_gas=intarr(nb_gas_reactions)
Formula_grain=intarr(nb_grain_reactions)
inum_gas=intarr(nb_gas_reactions)
inum_grain=intarr(nb_grain_reactions)

species_ED=strarr(nb_ED)

species_activation=strarr(6,nb_activations)
energy_activation=dblarr(nb_activations)

all_species=strarr(nb_gas_species+nb_grain_species)
all_charge=strarr(nb_gas_species+nb_grain_species)
all_elements=intarr(13,nb_gas_species+nb_grain_species)
all_Tmin=dblarr(nb_gas_reactions+nb_grain_reactions)
all_Tmax=dblarr(nb_gas_reactions+nb_grain_reactions)
all_inum=intarr(nb_gas_reactions+nb_grain_reactions)
all_itype=intarr(nb_gas_reactions+nb_grain_reactions)

aa=' ' 
n1=0
n2=intarr(13)
aa2=strarr(6)
d=0.D0
d2=dblarr(3)
n3=intarr(5)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; reading data
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

openr,1,gas_species_file
for i=0,nb_gas_species-1 do begin
	readf,1,format='(a11,14i3)',aa,n1,n2
    gas_species(i)=strcompress(aa, /remove_all)
    gas_charge(i)=n1
    gas_elements(*,i)=n2(*)
endfor
close,1

openr,1,grain_species_file
for i=0,nb_grain_species-1 do begin
	readf,1,format='(a11,14i3)',aa,n1,n2
    grain_species(i)=strcompress(aa, /remove_all)
    grain_charge(i)=n1
    grain_elements(*,i)=n2(*)
endfor
close,1
  
openr,1,activation_file
readf,1,aa
for i=0,nb_activations-1 do begin
	readf,1,format='(a11,a11,15x,4a11,11x,e9.2)',aa2,d
    species_activation(*,i)=strcompress(aa2, /remove_all)
    energy_activation(i)=d
endfor     
close,1

openr,1,surface_file
readf,1,aa
for i=0,nb_ED-1 do begin
	readf,1,format='(a11)',aa
	species_ED(i)=strcompress(aa, /remove_all)
endfor
close,1

openr,1,gas_reactions_file
readf,1,aa
for i=0,nb_gas_reactions-1 do begin
	readf,1,format='(2a11,12x,4a11,11x,3e11.3,24x,i2,2i7,i3,i6)',aa2,d2,n3
	gas_reactions(*,i)=strcompress(aa2, /remove_all)
	rates_gas(*,i)=d2(*)
	itype_gas(i)=n3(0)
	Trange_gas(0,i)=n3(1)
	Trange_gas(1,i)=n3(2)
	Formula_gas(i)=n3(3)
	inum_gas(i)=n3(4)
endfor
close,1

openr,1,grain_reactions_file
readf,1,aa
for i=0,nb_grain_reactions-1 do begin
	readf,1,format='(2a11,12x,4a11,11x,3e11.3,24x,i2,2i7,i3,i6)',aa2,d2,n3
	grain_reactions(*,i)=strcompress(aa2, /remove_all)
	rates_grain(*,i)=d2(*)
	itype_grain(i)=n3(0)
	Trange_grain(0,i)=n3(1)
	Trange_grain(1,i)=n3(2)
	Formula_grain(i)=n3(3)
	inum_grain(i)=n3(4)
endfor
close,1

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; test nb 1:
; check that all species in the gas-phase has an 
; equivalent in the grains J
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

print,'--------------------------------------'
print,' test nb 1:
print,'Check that all gas-phase species have a J equivalent'

all_species(0:nb_gas_species-1)=gas_species(0:nb_gas_species-1)
all_species(nb_gas_species:nb_gas_species+nb_grain_species-1)=grain_species(0:nb_grain_species-1)
all_charge(0:nb_gas_species-1)=gas_charge(0:nb_gas_species-1)
all_charge(nb_gas_species:nb_gas_species+nb_grain_species-1)=grain_charge(0:nb_grain_species-1)

for i=0,nb_gas_species+nb_grain_species-1 do begin
     if strmid(all_species(i),0,1) ne 'J' and strmid(all_species(i),0,1) ne 'K' and all_charge(i) eq 0 $
     and all_species(i) ne 'GRAIN0' and all_species(i) ne 'XH' then begin
            spec_search='J'+all_species(i)
            iwhere=where(all_species eq spec_search, icount)
            if icount eq 0 then print,'Species ',all_species(i),' does not have a J counterpart'
      endif
endfor
print,'--------------------------------------'

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; test nb 2:
; check that all J species have a K equivalent
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

print,'--------------------------------------'
print,'test nb 2:'
print,'Check that all J species have a K equivalent'

for i=0,nb_gas_species+nb_grain_species-1 do begin
     if strmid(all_species(i),0,1) eq 'J' then begin
            long=strlen(all_species(i))
            spec_search='K'+strmid(all_species(i), 1,long-1)
            iwhere=where(all_species eq spec_search, icount)
            if icount eq 0 then print,'Species ',all_species(i),' does not have a K counterpart'
      endif
endfor
print,'--------------------------------------'

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; test nb 3:
; check that all J species have a binding energy (and only one)
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

print,'--------------------------------------'
print,'test nb 3:'
print,'Check that all J species have a binding energy (and only one)'

for i=0,nb_gas_species+nb_grain_species-1 do begin
     if strmid(all_species(i),0,1) eq 'J' then begin
          iwhere=where(species_ED eq all_species(i), icount)
          if icount eq 0 then print,'Species ',all_species(i),' does not have a binding energy'
          if icount gt 1 then print,'Species ',all_species(i),' has more than one binding energy'
     endif
endfor
print,'--------------------------------------'

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; test nb 4:
; check that all K species have a binding energy (and only one)
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

print,'--------------------------------------'
print,'test nb 4:'
print,'Check that all K species have a binding energy (and only one)'

for i=0,nb_gas_species+nb_grain_species-1 do begin
     if strmid(all_species(i),0,1) eq 'K' then begin
          iwhere=where(species_ED eq all_species(i), icount)
          if icount eq 0 then print,'Species ',all_species(i),' does not have a binding energy'
          if icount gt 1 then print,'Species ',all_species(i),' has more than one binding energy'
     endif
endfor
print,'--------------------------------------'

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; test nb 5:
; check that all species listed with ED exist
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

print,'--------------------------------------'
print,'test nb 5:'
print,'Check that all species listed with ED exist'

for i=0,nb_ED-1 do begin
     if strmid(species_ED(i),0,1) ne '!' then begin
        iwhere=where(all_species eq species_ED(i), icount)
        if icount eq 0 then print,'Species ',species_ED(i),' does not exist'
     endif   
endfor
print,'--------------------------------------'


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; test nb 6:
; check that all gas-phase species have an ITYPE 99
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

print,'--------------------------------------'
print,'test nb 6:'
print,'Check that all gas phase species have a reaction of absorption on grains'

select_product=strarr(nb_grain_reactions)
select_product(*)=' '

for i=0,nb_grain_reactions-1 do begin
	if itype_grain(i) eq 99 then select_product(i)=grain_reactions(2,i)
endfor	

for i=0,nb_gas_species+nb_grain_species-1 do begin
     if strmid(all_species(i),0,1) ne 'J' and strmid(all_species(i),0,1) ne 'K' and all_charge(i) eq 0 $
     and all_species(i) ne 'GRAIN0' and all_species(i) ne 'XH' then begin
         spec_search='J'+all_species(i)
         iwhere=where(select_product eq spec_search, icount)
         if icount eq 0 then print,'Species ',all_species(i),' does not have an adsorption reaction (99)'
      endif
endfor
print,'--------------------------------------'

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; test nb 7:
; check that all J species have ITYPE 15, 16, 17 or 18,
; 19 or 20, 66, 67
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

print,'--------------------------------------'
print,'test nb 7:'
print,'Check that all J species have reactions of evaporation (15, 16, 66 and 67)'
print,'and reactions of dissociations (17 or 18 and 19 or 20)'

select_reactant=strarr(nb_grain_reactions)
select_reactant(*)=' '

all_elements(*,0:nb_gas_species-1)=gas_elements(*,0:nb_gas_species-1)
all_elements(*,nb_gas_species:nb_gas_species+nb_grain_species-1)=grain_elements(*,0:nb_grain_species-1)

for i=0,nb_grain_reactions-1 do begin
	if itype_grain(i) eq 15 then select_reactant(i)=grain_reactions(0,i)
endfor	

for i=0,nb_gas_species+nb_grain_species-1 do begin
    if strmid(all_species(i),0,1) eq 'J' then begin
         iwhere=where(select_reactant eq all_species(i), icount)
         if icount eq 0 then print,'Species ',all_species(i),' does not have an evaporation type 15'
      endif
endfor

select_reactant(*)=' '

for i=0,nb_grain_reactions-1 do begin
	if itype_grain(i) eq 16 then select_reactant(i)=grain_reactions(0,i)
endfor	

for i=0,nb_gas_species+nb_grain_species-1 do begin
    if strmid(all_species(i),0,1) eq 'J' then begin
         iwhere=where(select_reactant eq all_species(i), icount)
         if icount eq 0 then print,'Species ',all_species(i),' does not have an evaporation type 16'
      endif
endfor

select_reactant(*)=' '
select_element=intarr(13)

for i=0,nb_grain_reactions-1 do begin
	if itype_grain(i) eq 17 or itype_grain(i) eq 18 then select_reactant(i)=grain_reactions(0,i)
endfor	

for i=0,nb_gas_species+nb_grain_species-1 do begin
    select_element(*)=all_elements(*,i)
    if strmid(all_species(i),0,1) eq 'J' and total(select_element) gt 1. then begin
         iwhere=where(select_reactant eq all_species(i), icount)
         if icount eq 0 then print,'Species ',all_species(i),' does not have a dissociation type 17-18'
      endif
endfor

select_reactant(*)=' '

for i=0,nb_grain_reactions-1 do begin
	if itype_grain(i) eq 19 or itype_grain(i) eq 20 then select_reactant(i)=grain_reactions(0,i)
endfor	

for i=0,nb_gas_species+nb_grain_species-1 do begin
    select_element(*)=all_elements(*,i)
    if strmid(all_species(i),0,1) eq 'J' and total(select_element) gt 1. then begin
         iwhere=where(select_reactant eq all_species(i), icount)
         if icount eq 0 then print,'Species ',all_species(i),' does not have a dissociation type 19-20'
      endif
endfor

select_reactant(*)=' '

for i=0,nb_grain_reactions-1 do begin
	if itype_grain(i) eq 66 then select_reactant(i)=grain_reactions(0,i)
endfor	

for i=0,nb_gas_species+nb_grain_species-1 do begin
    if strmid(all_species(i),0,1) eq 'J' then begin
         iwhere=where(select_reactant eq all_species(i), icount)
         if icount eq 0 then print,'Species ',all_species(i),' does not have an evaporation type 66'
      endif
endfor

select_reactant(*)=' '

for i=0,nb_grain_reactions-1 do begin
	if itype_grain(i) eq 67 then select_reactant(i)=grain_reactions(0,i)
endfor	

for i=0,nb_gas_species+nb_grain_species-1 do begin
    if strmid(all_species(i),0,1) eq 'J' then begin
         iwhere=where(select_reactant eq all_species(i), icount)
         if icount eq 0 then print,'Species ',all_species(i),' does not have an evaporation type 67'
      endif
endfor

print,'--------------------------------------'

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; test nb 8:
; check that all J species have ITYPE 40
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

print,'--------------------------------------'
print,'test nb 8:'
print,'Check that all J species have a swapping reaction type 40'

select_reactant=strarr(nb_grain_reactions)
select_reactant(*)=' '

for i=0,nb_grain_reactions-1 do begin
	if itype_grain(i) eq 40 then select_reactant(i)=grain_reactions(0,i)
endfor	

for i=0,nb_gas_species+nb_grain_species-1 do begin
    if strmid(all_species(i),0,1) eq 'J' then begin
         iwhere=where(select_reactant eq all_species(i), icount)
         if icount eq 0 then print,'Species ',all_species(i),' does not haveswapping reaction (40)'
      endif
endfor
print,'--------------------------------------'

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; test nb 9:
; check that all J species have ITYPE 40
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

print,'--------------------------------------'
print,'test nb 9:'
print,'Check that all J species have a swapping reaction type 41'

select_reactant=strarr(nb_grain_reactions)
select_reactant(*)=' '

for i=0,nb_grain_reactions-1 do begin
	if itype_grain(i) eq 41 then select_reactant(i)=grain_reactions(0,i)
endfor	

for i=0,nb_gas_species+nb_grain_species-1 do begin
    if strmid(all_species(i),0,1) eq 'K' then begin
         iwhere=where(select_reactant eq all_species(i), icount)
         if icount eq 0 then print,'Species ',all_species(i),' does not haveswapping reaction (41)'
      endif
endfor
print,'--------------------------------------'

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; test nb 10:
; check that all neutral gas species have a dissociation type 1 or 2 and 3
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

print,'--------------------------------------'
print,'test nb 10:'
print,'Check that all neutral gas species have a dissociation type 1 or 2 and 3'

select_reactant=strarr(nb_gas_reactions)
select_reactant(*)=' '

for i=0,nb_gas_reactions-1 do begin
	if itype_gas(i) eq 1 or itype_gas(i) eq 2 then select_reactant(i)=gas_reactions(0,i)
endfor	

for i=0,nb_gas_species+nb_grain_species-1 do begin
     if strmid(all_species(i),0,1) ne 'J' and strmid(all_species(i),0,1) ne 'K' and all_charge(i) eq 0 $
     and all_species(i) ne 'GRAIN0' and all_species(i) ne 'XH' then begin
         iwhere=where(select_reactant eq all_species(i), icount)
         if icount eq 0 then print,'Species ',all_species(i),' does not have CR or CRP reactions (1 or 2)'
      endif
endfor

select_reactant(*)=' '

for i=0,nb_gas_reactions-1 do begin
	if itype_gas(i) eq 3 then select_reactant(i)=gas_reactions(0,i)
endfor	

for i=0,nb_gas_species+nb_grain_species-1 do begin
     if strmid(all_species(i),0,1) ne 'J' and strmid(all_species(i),0,1) ne 'K' and all_charge(i) eq 0 $
     and all_species(i) ne 'GRAIN0' and all_species(i) ne 'XH' then begin
         iwhere=where(select_reactant eq all_species(i), icount)
         if icount eq 0 then print,'Species ',all_species(i),' does not have Photo reactions (3)'
      endif
endfor


print,'--------------------------------------'

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; test nb 11:
; check that all species from the activation barrier file exist
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

print,'--------------------------------------'
print,'test nb 11:'
print,'Check that all species from the activation barrier file exist'

for i=0,nb_activations-1 do begin
	for j=0,5 do begin
	    if species_activation(j,i) ne '' then begin
			iwhere=where(all_species eq species_activation(j,i), icount)
			if icount eq 0 then print,'Species ',species_activation(j,i),' from the activation file does not exist'
        endif
    endfor
endfor
print,'--------------------------------------'

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; test nb 12:
; check the balance (charges and elements) of reactions in the activation energy file
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

print,'--------------------------------------'
print,'test nb 12:'
print,'Check the balance (charges and elements) of reactions in the activation energy file'

elements_select=intarr(13,6)
charge_select=intarr(6)

for i=0,nb_activations-1 do begin
elements_select(*,*)=0
charge_select(*)=0
     for j=0,5 do begin
	     iwhere=where(all_species eq species_activation(j,i), icount)
         if icount eq 1 then begin
         	elements_select(*,j)=all_elements(*,iwhere)
         	charge_select(j)=all_charge(iwhere)
         endif	
     endfor    
        
     if total(elements_select(*,0:1)) ne total(elements_select(*,2:5)) then print,'Reaction ',i+1,' is not balance in elements.'
     if total(charge_select(0:1)) ne total(charge_select(2:5)) then print,'Reaction ',i+1,' is not balance in charges.'
endfor     
print,'--------------------------------------'
     
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; test nb 13:
; check the balance (charges and elements) of reactions in the gas and grain reaction files
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

print,'--------------------------------------'
print,'test nb 13:'
print,'Check the balance (charges and elements) of reactions in the gas reaction files'

elements_select=intarr(13,6)
charge_select=intarr(6)

for i=0,nb_gas_species-1 do begin
elements_select(*,*)=0
charge_select(*)=0
	
	if strmid(gas_reactions(0,i),0,1) ne '!' then begin
     for j=0,5 do begin
	     iwhere=where(all_species eq gas_reactions(j,i), icount)
         if icount eq 1 then begin
         	elements_select(*,j)=all_elements(*,iwhere)
         	charge_select(j)=all_charge(iwhere)
         endif	
     endfor    
        
     if total(elements_select(*,0:1)) ne total(elements_select(*,2:5)) then print,'Reaction ',inum_gas(i),' is not balance in elements.'
     if total(charge_select(0:1)) ne total(charge_select(2:5)) then print,'Reaction ',inum_gas(i),' is not balance in charges.'
    endif  
endfor     

print,'Check the balance (charges and elements) of reactions in the grain reaction files'

for i=0,nb_grain_species-1 do begin
elements_select(*,*)=0
charge_select(*)=0

	if strmid(grain_reactions(0,i),0,1) ne '!' then begin
     for j=0,5 do begin
	     iwhere=where(all_species eq grain_reactions(j,i), icount)
         if icount eq 1 then begin
         	elements_select(*,j)=all_elements(*,iwhere)
         	charge_select(j)=all_charge(iwhere)
         endif	
     endfor    
        
     if total(elements_select(*,0:1)) ne total(elements_select(*,2:5)) then print,'Reaction ',inum_grain(i),' is not balance in elements.'
     if total(charge_select(0:1)) ne total(charge_select(2:5)) then print,'Reaction ',inum_grain(i),' is not balance in charges.'
	endif
endfor     

print,'--------------------------------------'

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; test nb 14:
; check that all gas-phase reactions with CR, CRP or Photon have the right formula (2)
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

print,'--------------------------------------'
print,'test nb 14:'
print,'Check that all gas-phase reactions with CR, CRP or Photon have the right formula (2)'

for i=0,nb_gas_species-1 do begin
	if strmid(gas_reactions(0,i),0,1) ne '!' then begin
		if gas_reactions(2,i) eq 'CR' or gas_reactions(2,i) eq 'CRP' or gas_reactions(2,i) eq 'Photon' then begin
			if Formula_gas(i) ne 2 then print,'Reaction ',inum_gas(i),' does not have the correct formula number.'
		endif
	endif
endfor

for i=0,nb_grain_species-1 do begin
	if strmid(grain_reactions(0,i),0,1) ne '!' and strmid(grain_reactions(0,i),0,1) ne 'J' then begin
		if grain_reactions(2,i) eq 'CR' or grain_reactions(2,i) eq 'CRP' or grain_reactions(2,i) eq 'Photon' then begin
			if Formula_grain(i) ne 2 then print,'Reaction ',inum_grain(i),' does not have the correct formula number.'
		endif
	endif
endfor


			
print,'--------------------------------------'

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; test nb 15:
; check the T range for reactions with the same reactants and products
; check the inum for those reactions
; check that the reactions with the same inum have the same reactants and products
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

print,'--------------------------------------'
print,'test nb 15:'
print,'Check the T range and inum for reactions with the same reactants and products'

all_Tmin(0:nb_gas_reactions-1)=Trange_gas(0,*)
all_Tmax(0:nb_gas_reactions-1)=Trange_gas(1,*)
all_Tmin(nb_gas_reactions:nb_gas_reactions+nb_grain_reactions-1)=Trange_grain(0,*)
all_Tmax(nb_gas_reactions:nb_gas_reactions+nb_grain_reactions-1)=Trange_grain(1,*)
all_inum(0:nb_gas_reactions-1)=inum_gas(*)
all_inum(nb_gas_reactions:nb_gas_reactions+nb_grain_reactions-1)=inum_grain(*)
all_itype(0:nb_gas_reactions-1)=itype_gas(*)
all_itype(nb_gas_reactions:nb_gas_reactions+nb_grain_reactions-1)=itype_grain(*)

table_ids_reactants=intarr(2,nb_gas_reactions+nb_grain_reactions)
table_ids_reactants(*,*)=0
table_ids_products=intarr(4,nb_gas_reactions+nb_grain_reactions)
table_ids_products(*,*)=0

for i=0,nb_gas_reactions-1 do begin
	if strmid(gas_reactions(0,i),0,1) ne '!' then begin
	for j=0,1 do begin
		iwhere=where(all_species eq gas_reactions(j,i), icount)
		if icount eq 1 then table_ids_reactants(j,i)=iwhere
		if gas_reactions(j,i) eq 'CR' or gas_reactions(j,i) eq 'CRP' or gas_reactions(j,i) eq 'Photon' or gas_reactions(j,i) eq '' then table_ids_reactants(j,i)=999
	endfor
	for j=0,3 do begin
		iwhere=where(all_species eq gas_reactions(j+2,i), icount)
		if icount eq 1 then table_ids_products(j,i)=iwhere
		if gas_reactions(j+2,i) eq 'CR' or gas_reactions(j+2,i) eq 'CRP' or gas_reactions(j+2,i) eq 'Photon' or gas_reactions(j+2,i) eq '' then table_ids_products(j,i)=999
	endfor
	endif

endfor	

for i=0,nb_grain_reactions-1 do begin
	if strmid(grain_reactions(0,i),0,1) ne '!' then begin
	for j=0,1 do begin
		iwhere=where(all_species eq grain_reactions(j,i), icount)
		if icount eq 1 then table_ids_reactants(j,nb_gas_reactions+i)=iwhere
		if grain_reactions(j,i) eq 'CR' or grain_reactions(j,i) eq 'CRP' or grain_reactions(j,i) eq 'Photon' or grain_reactions(j,i) eq '' then table_ids_reactants(j,nb_gas_reactions+i)=999
	endfor
	for j=0,3 do begin
		iwhere=where(all_species eq grain_reactions(j+2,i), icount)
		if icount eq 1 then table_ids_products(j,nb_gas_reactions+i)=iwhere
		if grain_reactions(j+2,i) eq 'CR' or grain_reactions(j+2,i) eq 'CRP' or grain_reactions(j+2,i) eq 'Photon' or grain_reactions(j+2,i) eq '' then table_ids_products(j,nb_gas_reactions+i)=999
	endfor
	endif
endfor	

order_table_ids_reactants=intarr(2,nb_gas_reactions+nb_grain_reactions)
order_table_ids_products=intarr(4,nb_gas_reactions+nb_grain_reactions)

for i=0,nb_gas_reactions+nb_grain_reactions-1 do order_table_ids_reactants(*,i)=table_ids_reactants(sort(table_ids_reactants(*,i)),i)
for i=0,nb_gas_reactions+nb_grain_reactions-1 do order_table_ids_products(*,i)=table_ids_products(sort(table_ids_products(*,i)),i)


select_ids=' '
all_ids=intarr(6)
all_ids(*)=0
ids_ascii=strarr(nb_gas_reactions+nb_grain_reactions)
ids_ascii(*)=' '

for i=0,nb_gas_reactions+nb_grain_reactions-1 do begin
	all_ids(0:1)=order_table_ids_reactants(0:1,i)
    all_ids(2:5)=order_table_ids_products(0:3,i)
    ids_ascii(i)=strjoin(all_ids, ' ')
endfor


select_itype=0


for i=0,nb_gas_reactions+nb_grain_reactions-1 do begin
	if strmid(ids_ascii(i),0,8) ne '       0' then begin
    	select_ids=ids_ascii(i)
   		select_itype=all_itype(i)
		iwhere=where(ids_ascii eq select_ids and all_itype eq select_itype, icount)
		if icount gt 1 then begin
			select_inum=intarr(icount)
			select_Tmin=dblarr(icount)
			order_Tmin=intarr(icount)
			select_Tmax=dblarr(icount)
			select_inum(*)=all_inum(iwhere)
		
			for j=0,icount-1 do if select_inum(j) ne select_inum(0) then print,'Reaction ',all_inum(i),' does not have the correct inum.'	
			select_Tmin(*)=all_Tmin(iwhere)
			select_Tmax(*)=all_Tmax(iwhere)
			order_Tmin=sort(select_Tmin)
			for j=0,icount-2 do if select_Tmin(order_Tmin(j+1)) ne select_Tmax(order_Tmin(j))+1.D0 then print,'Trange of reaction ',all_inum(i),' is not good'	
		endif	
	endif
		
endfor	

print,'Check that the reactions with the same inum have the same reactants and products.'

select_inum=0

for i=0,nb_gas_reactions+nb_grain_reactions-1 do begin
	if strmid(ids_ascii(i),0,8) ne '       0' then begin	
    	select_ids=ids_ascii(i)
		select_inum=all_inum(i)
		iwhere=where(all_inum eq select_inum, icount)
		if icount gt 1 then begin
			for j=0,icount-1 do if ids_ascii(iwhere(j)) ne select_ids then print,'Reaction ',select_inum,' has other reactions with the same number but not the same id.'
		endif
	endif
endfor
			
print,'--------------------------------------'



end            