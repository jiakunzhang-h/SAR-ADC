function p = configDifferentChargeRecyclingSwitchingAlgorithmsEnergyComparisonTest

  %% basic specification

  p.adcResolution = 10;
  p.adcResolutionArray = 3 : 16;
  p.fftLen = 4096;
  p.vRef = 0.5;
  p.fs = 10e6;
  p.randomInputFrequency = true;
  p.toneBin = 103;
  p.vcm = 0.6;
  p.inputAmplitude = 1.2;
  p.k = 1.380649e-23;   
  p.temperature = 300;  
  
   %% histogram test specification

  p.rampOffset = p.vRef / 2 .^ p.adcResolution / 1000;

  %% CDAC specification

  p.smallestCap = 100e-15;
  p.numOfSmallestCap = 1;
  p.unitCap = p.smallestCap * p.numOfSmallestCap;
  p.mismatchStd = 0;
  p.capPar = 0;
  p.bottomCapPar = 20e-15;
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

  p.capGenerationFunctionList = { @genCbwCdac, @genCbwCdac, @genCbwCdac, @genSbwCdac, @genSbwCdac};

  p.conversionFunctionList = { @cbwSarAdc, @cbwTwoStepSarAdc, @cbwChargeSharingSarAdc, @sbwSarAdc, @sbwSarAdc };
  p.bottomParArray = [ 20e-15, 20e-15, 20e-15, 20e-15, 0 ];
  parConfig = repmat( p, 1, numel( p.capGenerationFunctionList ) );

  for iBottomPar = 1 : numel( p.capGenerationFunctionList )
    parConfig( iBottomPar ).bottomCapPar = p.bottomParArray( iBottomPar );
    end

  p.parConfig = parConfig;

end