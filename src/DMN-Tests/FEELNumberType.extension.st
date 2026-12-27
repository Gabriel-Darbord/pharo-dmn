Extension { #name : 'FEELNumberType' }

{ #category : '*DMN-Tests' }
FEELNumberType >> judge: aValue on: aStream [
	"Nobody asks for more than 30 digits: the standard leaves the last ones of 34 open."

	aStream << (FEELType textOf: (aValue plusIn: (DecimalContext precision: 30)))
]
