Extension { #name : 'Duration' }

{ #category : '*DMN-FEEL' }
Duration >> asFEELValue [

	^ FEELDaysDuration nanoseconds: self asNanoSeconds
]
