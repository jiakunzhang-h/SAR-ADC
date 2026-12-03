
function [conversionResult, cdacTrace, switchingEnergy] = cbwChargeSharingSarAdc( sample, p, capArray )

  %% SAR logic initialization

  digitalWord = zeros( 1, p.adcResolution );
  cdacTrace = nan( 1, 2 * p.adcResolution - 1 );

  iTrace = 0;

  %% storage the initial control signal

  if nargout > 2
    switchingEnergy = 0;
    numCap = numel( capArray );

    topVoltageList = nan( 1, 2 * p.adcResolution );
    bottomVoltageList = nan( 2 * p.adcResolution, numCap );

    topVoltageList( 1 ) = p.vcm;
    bottomVoltageList( 1, : ) = ones( 1, numCap ) * sample;
  end

  %% binary search

  for iCycle = 1 : p.adcResolution

    %% determine the number of switching steps

    numStep = 1 + ( iCycle > 1 && compVout );

    %% capacitor switching

    for iStep = 1 : numStep

      %% up transition

      if numStep == 1

        digitalWord( iCycle ) = 1;

      %% charge sharing

      elseif iStep == 1

        sharingRatio = capArray( iCycle - 1 ) / ( capArray( iCycle - 1 ) + capArray( iCycle ) );

        digitalWord( iCycle - 1 ) = sharingRatio;
        digitalWord( iCycle ) = sharingRatio;

      %% down transition

      else

        digitalWord( iCycle - 1 ) = 0;
        digitalWord( iCycle ) = 1;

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

        %% no reference energy during charge sharing

        if ~( numStep == 2 && iStep == 1 )

          switchingEnergy = switchingEnergy + calculateSingleEndedSwitchingEnergy( p, capArray, controlVoltage, deltaTopVoltage );

        end

      end

    end

    %% Comparator

    compVout = comparator( vCompIn, p.vcm, p );

    %% determine the last bit

    if iCycle == p.adcResolution
      digitalWord = sarLogic( digitalWord, iCycle, compVout );
    end

  end

  %% remove unused trace elements

  cdacTrace = cdacTrace( 1 : iTrace );

  %% output

  conversionResult = digitalWord;

end
