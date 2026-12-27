Extension { #name : 'DMNNode' }

{ #category : '*DMN-Inspector' }
DMNNode >> graphColor [

	^ Color r: 1 g: 0.95 b: 0.75
]

{ #category : '*DMN-Inspector' }
DMNNode >> graphNeeds [
	"The nodes that have an arrow to me in the graph."

	^ self requirements
]

{ #category : '*DMN-Inspector' }
DMNNode >> graphShapeOf: anExtent [
	"A decision is a box."

	^ RSBox new
		  extent: anExtent;
		  yourself
]

{ #category : '*DMN-Inspector' }
DMNNode >> isPale [

	^ false
]
