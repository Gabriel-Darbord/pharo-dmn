Extension { #name : 'FEELContextType' }

{ #category : '*DMN-Tests' }
FEELContextType >> judge: aValue on: aStream [

	aStream nextPut: ${.
	aValue keys sorted
		do: [ :each |
				FEELType string judge: each on: aStream.
				aStream << ': '.
				(aValue at: each) feelType judge: (aValue at: each) on: aStream ]
		separatedBy: [ aStream << ', ' ].
	aStream nextPut: $}
]
