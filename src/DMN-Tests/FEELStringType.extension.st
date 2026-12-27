Extension { #name : 'FEELStringType' }

{ #category : '*DMN-Tests' }
FEELStringType >> judge: aValue on: aStream [

	aStream nextPut: $".
	aValue do: [ :each |
			('"\' includes: each) ifTrue: [ aStream nextPut: $\ ].
			aStream nextPut: each ].
	aStream nextPut: $"
]
