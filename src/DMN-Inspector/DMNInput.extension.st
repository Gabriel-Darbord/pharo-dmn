Extension { #name : 'DMNInput' }

{ #category : '*DMN-Inspector' }
DMNInput >> graphColor [

	^ Color r: 0.82 g: 0.91 b: 1
]

{ #category : '*DMN-Inspector' }
DMNInput >> graphShapeOf: anExtent [
	"Input data are a box with round ends."

	^ RSBox new
		  extent: anExtent;
		  cornerRadius: anExtent y / 2;
		  yourself
]
