Extension { #name : 'DMNService' }

{ #category : '*DMN-Inspector' }
DMNService >> graphColor [

	^ Color r: 0.93 g: 0.88 b: 0.97
]

{ #category : '*DMN-Inspector' }
DMNService >> graphNeeds [

	^ outputs
]

{ #category : '*DMN-Inspector' }
DMNService >> graphShapeOf: anExtent [
	"A service is a box with round corners."

	^ RSBox new
		  extent: anExtent;
		  cornerRadius: 10;
		  yourself
]
