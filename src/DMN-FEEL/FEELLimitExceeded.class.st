"
I stop a run that takes too many steps, too much memory or too many nested calls. FEELLimits says how many.

	(FEEL expression: 'count(for i in 1..1000000000 return i)') value ""signals me""
"
Class {
	#name : 'FEELLimitExceeded',
	#superclass : 'FEELException',
	#category : 'DMN-FEEL-Exceptions',
	#package : 'DMN-FEEL',
	#tag : 'Exceptions'
}
