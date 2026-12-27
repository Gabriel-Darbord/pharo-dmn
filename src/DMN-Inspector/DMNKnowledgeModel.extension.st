Extension { #name : 'DMNKnowledgeModel' }

{ #category : '*DMN-Inspector' }
DMNKnowledgeModel >> graphColor [

	^ Color r: 0.87 g: 0.95 b: 0.85
]

{ #category : '*DMN-Inspector' }
DMNKnowledgeModel >> graphShapeOf: anExtent [
	"Knowledge is a box with two cut corners."

	| right bottom cut |
	right := anExtent x / 2.
	bottom := anExtent y / 2.
	cut := 10.
	^ RSPolygon new
		  points: {
				  (cut - right @ bottom negated).
				  (right @ bottom negated).
				  (right @ (bottom - cut)).
				  (right - cut @ bottom).
				  (right negated @ bottom).
				  (right negated @ (cut - bottom)) };
		  yourself
]
