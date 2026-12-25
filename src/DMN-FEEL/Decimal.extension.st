Extension { #name : 'Decimal' }

{ #category : '*DMN-FEEL' }
Decimal >> asFEELValue [

	self isFinite ifFalse: [ ^ FEELException signal: 'FEEL has no value for ' , self printString ].
	^ self
]
