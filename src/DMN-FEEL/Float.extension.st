Extension { #name : 'Float' }

{ #category : '*DMN-FEEL' }
Float >> asFEELValue [
	"Take the number as it is written: 0.1 becomes 0.1, and not the long number that the Float holds."

	self isFinite ifFalse: [ ^ self asDecimal asFEELValue ].
	^ Decimal fromString: self printString
]
