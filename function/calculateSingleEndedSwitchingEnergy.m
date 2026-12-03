
function switchingEnergy = calculateSingleEndedSwitchingEnergy( p, capArray, controlVoltage, deltaTopVoltage )

  %% modeling preparation

  capArray = capArray( : );

  lastControl = controlVoltage.lastBottomVoltage( : );
  control = controlVoltage.bottomVoltage( : );

  %% generate bottom-plate parasitic capacitance array

  bottomCapParArray = p.bottomCapPar / p.unitCap * capArray;

  %% calculate bottom-plate voltage variation

  deltaBottomVoltage = control - lastControl;

  %% calculate charge supplied to the main capacitor array

  deltaCharge = capArray .* ( deltaBottomVoltage - deltaTopVoltage );

  %% calculate charge supplied to bottom-plate parasitic capacitors

  deltaParCharge = bottomCapParArray .* deltaBottomVoltage;

  %% calculate the switching energy

  energy = sum( ( deltaCharge + deltaParCharge ) .* control );

  %% calculate energy in pJ

  switchingEnergy = energy * 10 .^ 12;

end
