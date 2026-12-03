function samples = genRampSamplesForEnergyComparison( p )

  %% calculate LSB

  voltageLSB = p.vRef / 2 .^ p.adcResolution;

  %% generate ramp signal

  samples = p.rampOffset : voltageLSB : p.vRef;

end