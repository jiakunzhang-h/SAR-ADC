function [conversionResult, cdacTrace, switchingEnergy] = sbwSarAdc( sample, p, capArray )

  %% SAR logic initialization

  digitalWord = nan( 1, p.adcResolution );
  cdacTrace = nan( 1, p.adcResolution );
  controlSignal = zeros( 1, 2 * p.adcResolution );
  if nargout > 2
    switchingEnergy = 0;
    numCap = numel( capArray );
    topVoltageList = nan( 1, p.adcResolution + 1 );
    bottomVoltageList = nan( p.adcResolution + 1, numCap );
    topVoltageList( 1 ) = p.vcm;
    bottomVoltageList( 1, : ) = ones( 1, numCap ) * sample;
  end

  %% calculate thermal noise

  %%capTotal = sum( capArray );
  %%thermalNoiseStd = sqrt( p.k * p.temperature / capTotal );
  %%thermalNoise = normrnd( 0, thermalNoiseStd );

  %% inject thermal noise

  %%sample = sample + thermalNoise;

  %% Trial current bit

  controlSignal( 1 : p.adcResolution ) = 1;

  %% binary search

  for iCycle = 1 : p.adcResolution

    %% CDAC

    vCompIn = sbwCdac( sample, p, capArray, controlSignal );
    cdacTrace( iCycle ) = vCompIn + sample;

    %% Comparator

    compVout = comparator( vCompIn, p.vcm, p );
    digitalWord( iCycle ) = ~ compVout;
    if nargout > 2
      bottomVoltageList( iCycle + 1, : ) = controlSignal * p.vRef;
      topVoltageList( iCycle + 1 ) = vCompIn;
      deltaTopVoltage =  topVoltageList( iCycle + 1 ) -  topVoltageList( iCycle );
      controlVoltage.lastBottomVoltage = bottomVoltageList( iCycle, : );
      controlVoltage.bottomVoltage = bottomVoltageList( iCycle + 1, : );
      switchingEnergy = switchingEnergy + calculateSingleEndedSwitchingEnergy( p, capArray, controlVoltage, deltaTopVoltage );
    end

    %% SAR Logic

    controlSignal = sbwSarLogic( p, controlSignal, iCycle, compVout );

  end

  %% output

  conversionResult = digitalWord;

end