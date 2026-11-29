function p = configDifferentSwitchingAlgorithmsEnergyComparisonTest

  %% basic specification

  p.adcResolution = 10;
  p.adcResolutionArray = 3 : 16;
  p.fftLen = 4096;
  p.vRef = 1.2;
  p.fs = 10e6;
  p.randomInputFrequency = true;
  p.toneBin = 103;
  p.vcm = 0.6;
  p.inputAmplitude = 1.2;
  p.k = 1.380649e-23;   
  p.temperature = 300;  
  
   %% histogram test specification

  p.rampOffset = 2 * p.vRef / 2 .^ p.adcResolution / 1000;

  %% CDAC specification

  p.smallestCap = 50e-15;
  p.numOfSmallestCap = 1;
  p.unitCap = p.smallestCap * p.numOfSmallestCap;
  p.mismatchStd = 0;
  p.capPar = 0;
  p.mainArraySize = 6;
  p.subArraySize = 5;
  p.capParMain = 0;
  p.capParSub = 0;
  p.dacTopology = 'split-array_type-3';
  p.matching = 'good';
  p.bridgeCapWeight = 1;
  
  %% Comparator specification

  p.compVos = 0;
  p.compNoise = 0;
  
  %% simulation specification

  p.capGenerationFunctionList = { ...
  @genDifferentialCbwCdac, @genDifferentialSbwCdac, ...
  @genEnergySavingCdac, @genDifferentialMonotonicCbwCdac, ...
  @genMergedCapacitorCbwCdac, @genInvertedMergedCapacitorCbwCdac ...
  @genDifferentialSplitMonotonicCdac
  };

  p.conversionFunctionList = { ...
  @differentialCbwConventionalSarAdc, @differentialSbwSarAdc, ...
  @differentialEnergySavingSarAdc, @differentialCbwMonotonicSarAdc, ...
  @differentialMergedCapacitorSarAdc, @differentialInvertedMergedCapacitorSarAdc ...
  @differentialSplitMonotonicSarAdc
  };

end