"
I am a box with an if, a then and an else.

Instance Variables
	condition, consequence, alternative: a DMNExpression
"
Class {
	#name : 'DMNConditional',
	#superclass : 'DMNExpression',
	#instVars : [
		'condition',
		'consequence',
		'alternative'
	],
	#category : 'DMN-Expressions',
	#package : 'DMN',
	#tag : 'Expressions'
}

{ #category : 'accessing' }
DMNConditional class >> kind [

	^ 'conditional'
]

{ #category : 'accessing' }
DMNConditional >> alternative [

	^ alternative
]

{ #category : 'enumerating' }
DMNConditional >> children [

	^ {
		  condition.
		  consequence.
		  alternative }
]

{ #category : 'accessing' }
DMNConditional >> condition [

	^ condition
]

{ #category : 'accessing' }
DMNConditional >> consequence [

	^ consequence
]

{ #category : 'evaluating' }
DMNConditional >> evaluateIn: aFEELScope [

	^ (((DMNCondition on: condition) valueIn: aFEELScope) == true
		   ifTrue: [ consequence ]
		   ifFalse: [ alternative ]) valueIn: aFEELScope
]

{ #category : 'initialization' }
DMNConditional >> if: aDMNExpression then: thenExpression else: elseExpression [

	condition := self own: aDMNExpression.
	consequence := self own: thenExpression.
	alternative := self own: elseExpression
]

{ #category : 'private' }
DMNConditional >> typeOfParts [

	| first |
	first := consequence staticType.
	^ first isAny
		  ifTrue: [ alternative staticType ]
		  ifFalse: [ first ]
]
