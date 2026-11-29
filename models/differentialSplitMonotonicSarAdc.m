
function [conversionResult, cdacTrace, switchingEnergy] = differentialSplitMonotonicSarAdc( samplePositive, sampleNegative, p, capArray )

  digitalWord = nan( 1, p.adcResolution );
  numBit = 0;
  capIndex = 0;
  lastCapIndex = 0;

  monotonicControl = ones( 1, capArray.numMonotonicArray );
  posSplitControl = ones( 1, capArray.numSingleSbwArray );
  negSplitControl = zeros( 1, capArray.numSingleSbwArray );

  positiveControl = [ posSplitControl, negSplitControl, monotonicControl ];
  negativeControl = [ negSplitControl, posSplitControl, monotonicControl ];

  positiveVin = samplePositive;
  negativeVin = sampleNegative;

  %% allocate storage for CDAC trace

  if nargout > 1
    cdacTrace = nan( p.adcResolution + 2, 2 );
    cdacTrace( 1, : ) = [ samplePositive, sampleNegative ];
    cdacTrace( 2, : ) = [ positiveVin, negativeVin ];
  end

  %% initialize switching energy

  if nargout > 2
    switchingEnergy = 0;
  end

  %% successive approximation

  for iCycle = 1 : p.adcResolution + 1
    compOutput = comparator( positiveVin, negativeVin, p );

    %% quarter approximation

    if numBit == 0
      if iCycle == 1
        firstComparison = compOutput;
        capIndex = 1;
      elseif iCycle == 2 && compOutput ~= firstComparison

        %% input range within +/- Vref / 4

        digitalWord( 1 : 3 ) = [ firstComparison, ~firstComparison, ~firstComparison ];
        numBit = 3;
        capIndex = 4;
      elseif iCycle == 3 && compOutput ~= firstComparison

        %% input range between Vref / 4 and Vref / 2

        digitalWord( 1 : 3 ) = [ firstComparison, ~firstComparison, firstComparison ];
        numBit = 3;
        capIndex = 4;
      elseif iCycle == 4

        %% input range outside +/- Vref / 2

        digitalWord( 1 : 3 ) = [ firstComparison, firstComparison, compOutput ];
        numBit = 3;
        capIndex = 4;

      else

        %% continue quarter approximation
        capIndex = iCycle;
      end
    %% binary search
    else
      numBit = numBit + 1;
      digitalWord( numBit ) = compOutput;

      if numBit == p.adcResolution
        break;
      end

      capIndex = capIndex + 1;

    end

    %% save previous CDAC voltage

    lastTopVoltage = [ positiveVin, negativeVin ];

    %% save previous bottom voltage

    if nargout > 2
      controlVoltage.lastBottomVoltage = p.vRef * [ positiveControl( : ), negativeControl( : ) ];
    end

    [positiveControl, negativeControl] = differentialSplitMonotonicSarLogic( capArray, positiveControl, negativeControl, capIndex, compOutput );

    %% CDAC

    positiveVin = differentialSplitMonotonicCdac( samplePositive, p, capArray.positiveCapArray, capArray.initPosCapArray, positiveControl );
    negativeVin = differentialSplitMonotonicCdac( sampleNegative, p, capArray.negativeCapArray, capArray.initNegCapArray, negativeControl );

    %% save CDAC trace

    if nargout > 1

      %% fill skipped switching stages

      if capIndex > lastCapIndex + 1
        cdacTrace( lastCapIndex + 3 : capIndex + 1, : ) = repmat( lastTopVoltage, capIndex - lastCapIndex - 1, 1 );
      end

      %% save current CDAC voltage

      cdacTrace( capIndex + 2, : ) = [ positiveVin, negativeVin ];

    end

    %% calculate switching energy

    if nargout > 2
      controlVoltage.bottomVoltage = p.vRef * [ positiveControl( : ), negativeControl( : ) ];
      deltaTopVoltage = [ positiveVin, negativeVin ] - lastTopVoltage;
      switchingEnergy = switchingEnergy + calculateSwitchingEnergy( p, capArray, controlVoltage, deltaTopVoltage );
    end

    %% update capacitor index
    
    lastCapIndex = capIndex;

  end

  %% output

  conversionResult = digitalWord;

end
