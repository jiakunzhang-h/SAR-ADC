function capArray = genDifferentialSplitMonotonicCdac( p )

  %% generate monotonic weight CDAC

  monotonicWeightCDAC = 2 .^ ( floor( p.adcResolution / 2 ) - 1 : -1 : 0 );

  %% include dummy capacitor

  monotonicWeightArray = [monotonicWeightCDAC, 1];
  capArray.numMonotonicArray = length( monotonicWeightCDAC ) + 1;

  %% generate split capacitor array

  splitWeightCDAC = 2 .^ [ p.adcResolution - 4, p.adcResolution - 4, p.adcResolution - 4 : -1 : floor( p.adcResolution / 2 ) - 1 ];
  splitWeightArray = [splitWeightCDAC, splitWeightCDAC];
  capArray.numSingleSbwArray = length( splitWeightCDAC );

  %% generate total capacitor array

  totalWeightArray = [splitWeightArray, monotonicWeightArray];

  %% actual capacitor array

  capArray.positiveCapArray = p.unitCap * normrnd( totalWeightArray, p.mismatchStd .* sqrt( totalWeightArray ) / p.numOfSmallestCap );

  capArray.negativeCapArray = p.unitCap * normrnd( totalWeightArray, p.mismatchStd .* sqrt( totalWeightArray ) / p.numOfSmallestCap );

  initPosIndex = [ 1 : capArray.numSingleSbwArray, 2 * capArray.numSingleSbwArray + 1 : numel( capArray.positiveCapArray ) ];
  initNegIndex = [ capArray.numSingleSbwArray + 1 : numel( capArray.negativeCapArray ) ];

  capArray.initPosCapArray = capArray.positiveCapArray( initPosIndex );
  capArray.initNegCapArray = capArray.negativeCapArray( initNegIndex );

end