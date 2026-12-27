Extension { #name : 'FEELListType' }

{ #category : '*DMN-Tests' }
FEELListType >> judge: aValue on: aStream [

	aStream nextPut: $[.
	aValue do: [ :each | each feelType judge: each on: aStream ] separatedBy: [ aStream << ', ' ].
	aStream nextPut: $]
]
