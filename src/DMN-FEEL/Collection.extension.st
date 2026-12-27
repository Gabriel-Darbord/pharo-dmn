Extension { #name : 'Collection' }

{ #category : '*DMN-FEEL' }
Collection >> asFEELValue [

	FEELRun countSteps: self size.
	^ Array streamContents: [ :stream | self do: [ :each | stream nextPut: each asFEELValue ] ]
]

{ #category : '*DMN-FEEL' }
Collection >> feelType [

	^ FEELType list
]
