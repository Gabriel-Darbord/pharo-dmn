"
I am if ... then ... else. A condition that is not true gives the part after else.

	(FEELParser on: 'if 1 < 2 then ""a"" else ""b""') expression
"
Class {
	#name : 'FEELIfNode',
	#superclass : 'FEELNode',
	#instVars : [
		'condition',
		'consequence',
		'alternative'
	],
	#category : 'DMN-FEEL-Nodes',
	#package : 'DMN-FEEL',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
FEELIfNode >> children [

	^ {
		  condition.
		  consequence.
		  alternative }
]

{ #category : 'evaluating' }
FEELIfNode >> evaluateIn: aFEELScope [

	^ ((condition valueIn: aFEELScope) == true
		   ifTrue: [ consequence ]
		   ifFalse: [ alternative ]) valueIn: aFEELScope
]

{ #category : 'initialization' }
FEELIfNode >> setCondition: aNode then: thenNode else: elseNode [

	condition := aNode.
	consequence := thenNode.
	alternative := elseNode
]

{ #category : 'accessing' }
FEELIfNode >> staticType [

	| type |
	type := consequence staticType.
	^ type isAny
		  ifTrue: [ alternative staticType ]
		  ifFalse: [ type ]
]
