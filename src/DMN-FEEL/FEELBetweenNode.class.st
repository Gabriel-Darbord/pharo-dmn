"
I am a test such as x between 1 and 10. Both ends belong to it.

	(FEELParser on: '5 between 1 and 10') expression
"
Class {
	#name : 'FEELBetweenNode',
	#superclass : 'FEELNode',
	#instVars : [
		'operand',
		'low',
		'high'
	],
	#category : 'DMN-FEEL-Nodes',
	#package : 'DMN-FEEL',
	#tag : 'Nodes'
}

{ #category : 'analysis' }
FEELBetweenNode >> addConstantsTo: anAxis [

	(operand isInput and: [ low isConstant and: [ high isConstant ] ]) ifFalse: [ ^ false ].
	anAxis
		addBound: low;
		addBound: high.
	^ true
]

{ #category : 'accessing' }
FEELBetweenNode >> children [

	^ {
		  operand.
		  low.
		  high }
]

{ #category : 'evaluating' }
FEELBetweenNode >> evaluateIn: aFEELScope [

	| value range |
	value := operand valueIn: aFEELScope.
	range := FEELRange from: (low valueIn: aFEELScope) to: (high valueIn: aFEELScope).
	^ (range includes: value) ifNil: [
			  FEELFailure signal: ('I cannot compare {1} with the ends of {2}' format: {
						   (FEELType shortTextOf: value).
						   (FEELType shortTextOf: range) }) ]
]

{ #category : 'initialization' }
FEELBetweenNode >> setOperand: aNode low: lowNode high: highNode [

	operand := aNode.
	low := lowNode.
	high := highNode
]

{ #category : 'accessing' }
FEELBetweenNode >> staticType [

	^ FEELType boolean
]
