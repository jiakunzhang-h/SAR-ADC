
function [conversionResult, cdacTrace, switchingEnergy] = cbwTwoStepSarAdc( sample, p, capArray )

  digitalWord = zeros( 1, p.adcResolution );
  cdacTrace = nan( 1, 2 * p.adcResolution - 1 );
  iTrace = 0;

  if nargout > 2
    switchingEnergy = 0;
    numCap = numel( capArray );
    topVoltageList = nan( 1, 2 * p.adcResolution );
    bottomVoltageList = nan( 2 * p.adcResolution, numCap );
    topVoltageList( 1 ) = p.vcm;
    bottomVoltageList( 1, : ) = ones( 1, numCap ) * sample;
  end

  for iCycle = 1 : p.adcResolution

    %% determine the number of switching steps

    numStep = 1 + ( iCycle > 1 );

    %% capacitor switching

    for iStep = 1 : numStep

      %% Step 1: trial current bit

      if iStep == 1
        digitalWord( iCycle ) = 1;

      %% Step 2: determine previous bit

      else
        digitalWord = sarLogic( digitalWord, iCycle - 1, compVout );
      end

      %% CDAC

      vCompIn = cbwCdac( sample, p, capArray, digitalWord, 0 );

      %% save CDAC trace

      iTrace = iTrace + 1;
      cdacTrace( iTrace ) = vCompIn + sample;

      %% calculate switching energy

      if nargout > 2

        bottomVoltageList( iTrace + 1, : ) = [ digitalWord, 0 ] * p.vRef;
        topVoltageList( iTrace + 1 ) = vCompIn;

        deltaTopVoltage = topVoltageList( iTrace + 1 ) - topVoltageList( iTrace );

        controlVoltage.lastBottomVoltage = bottomVoltageList( iTrace, : );
        controlVoltage.bottomVoltage = bottomVoltageList( iTrace + 1, : );

        switchingEnergy = switchingEnergy + calculateSingleEndedSwitchingEnergy( p, capArray, controlVoltage, deltaTopVoltage );

      end

    end

    %% Comparator

    compVout = comparator( vCompIn, p.vcm, p );

    %% determine the last bit

    if iCycle == p.adcResolution
      digitalWord = sarLogic( digitalWord, iCycle, compVout );
    end

  end

  %% output

  conversionResult = digitalWord;

end
