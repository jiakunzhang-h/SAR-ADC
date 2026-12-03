function [conversionResult, cdacTrace, switchingEnergy] = cbwSarAdc( sample, p, capArray )

  %% SAR logic initialization

  digitalWord = zeros( 1, p.adcResolution );
  cdacTrace = nan( 1, p.adcResolution );

  %% storage the initial control signal

  if nargout > 2
    switchingEnergy = 0;
    numCap = numel( capArray );
    topVoltageList = nan( 1, p.adcResolution + 1 );
    bottomVoltageList = nan( p.adcResolution + 1, numCap );
    topVoltageList( 1 ) = p.vcm;
    bottomVoltageList( 1, : ) = ones( 1, numCap ) * sample;
  end

  % %% calculate thermal noise
  % 
  % capTotal = sum( capArray );
  % thermalNoiseStd = sqrt( p.k * p.temperature / capTotal );
  % thermalNoise = normrnd( 0, thermalNoiseStd );
  % 
  % %% inject thermal noise
  % 
  % sample = sample + thermalNoise;

  %% binary search

  for iCycle = 1 : p.adcResolution

    %% Trial current bit

    digitalWord( iCycle ) = 1;

    %% CDAC

    vCompIn = cbwCdac( sample, p, capArray, digitalWord, 0 );
    cdacTrace( iCycle ) = vCompIn + sample;

    %% Comparator

    compVout = comparator( vCompIn, p.vcm, p );

    if nargout > 2
      bottomVoltageList( iCycle + 1, : ) = [ digitalWord, 0 ] * p.vRef;
      topVoltageList( iCycle + 1 ) = vCompIn;
      deltaTopVoltage =  topVoltageList( iCycle + 1 ) -  topVoltageList( iCycle );
      controlVoltage.lastBottomVoltage = bottomVoltageList( iCycle, : );
      controlVoltage.bottomVoltage = bottomVoltageList( iCycle + 1, : );
      switchingEnergy = switchingEnergy + calculateSingleEndedSwitchingEnergy( p, capArray, controlVoltage, deltaTopVoltage );
    end

    %% SAR Logic

    digitalWord = sarLogic( digitalWord, iCycle, compVout );

  end

  %% output
  
  conversionResult = digitalWord;

end