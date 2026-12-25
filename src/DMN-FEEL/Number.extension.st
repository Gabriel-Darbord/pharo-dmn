Extension { #name : 'Number' }

{ #category : '*DMN-FEEL' }
Number >> asFEELValue [

	^ self asDecimal
]

{ #category : '*DMN-FEEL' }
Number >> feelType [

	^ FEELType number
]
