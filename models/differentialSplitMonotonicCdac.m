
function Vdac = differentialSplitMonotonicCdac( Vin, p, capArray, initCapArray, controlSignal )

  %% modeling preparation

  capTotal = sum( capArray );
  capInitial = sum( initCapArray );

  %% considering the parasitic capacitance

  H = capArray * controlSignal .' / ( capTotal + p.capPar ) - capInitial / ( capTotal + p.capPar );

  %% calculate vdac

  Vdac = Vin + p.vRef * H;

end