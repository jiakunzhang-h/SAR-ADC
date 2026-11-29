
function [positiveControl, negativeControl] = differentialSplitMonotonicSarLogic( capArray, positiveControl, negativeControl, capIndex, compOutput )

  %% determine the number of split capacitors

  numSplit = capArray.numSingleSbwArray;

  %% split-monotonic switching

  if capIndex <= numSplit

    if compOutput == 0
      positiveControl( capIndex ) = 1;
      positiveControl( capIndex + numSplit ) = 1;
      negativeControl( capIndex ) = 0;
      negativeControl( capIndex + numSplit ) = 0;
    else
      positiveControl( capIndex ) = 0;
      positiveControl( capIndex + numSplit ) = 0;
      negativeControl( capIndex ) = 1;
      negativeControl( capIndex + numSplit ) = 1;
    end

  %% monotonic switching

  else
    monoIndex = capIndex + numSplit;
    if compOutput == 0
      negativeControl( monoIndex ) = 0;
    else
      positiveControl( monoIndex ) = 0;
    end
  end

end
