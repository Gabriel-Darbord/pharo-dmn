Extension { #name : 'FEELDaysDurationType' }

{ #category : '*DMN-Tests' }
FEELDaysDurationType >> judge: aValue on: aStream [

	aStream << 'seconds '.
	FEELType number judge: aValue nanoseconds asDecimal / 1000000000 asDecimal on: aStream
]
