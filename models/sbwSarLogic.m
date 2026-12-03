function controlSignal = sbwSarLogic( p, controlSignal, bitIndex, compOutput )

  %% determine the control signals

  controlSignal( bitIndex ) = ~compOutput;
  controlSignal( bitIndex + p.adcResolution ) = ~compOutput;

end