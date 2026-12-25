Extension { #name : 'Collection' }

{ #category : '*DMN-FEEL' }
Collection >> asFEELValue [

	^ Array streamContents: [ :stream | self do: [ :each | stream nextPut: each asFEELValue ] ]
]

{ #category : '*DMN-FEEL' }
Collection >> feelType [

	^ FEELType list
]
