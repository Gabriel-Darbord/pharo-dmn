Extension { #name : 'FEELMonthsDurationType' }

{ #category : '*DMN-Tests' }
FEELMonthsDurationType >> judge: aValue on: aStream [

	aStream << 'months '.
	aStream print: aValue amount
]
