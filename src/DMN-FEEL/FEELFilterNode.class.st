"
I am a list with brackets after it. A number takes one element, and a condition takes the elements for which it is true.

	(FEELParser on: '[1, 2, 3][item > 1]') expression
"
Class {
	#name : 'FEELFilterNode',
	#superclass : 'FEELNode',
	#instVars : [
		'target',
		'condition'
	],
	#category : 'DMN-FEEL-Nodes',
	#package : 'DMN-FEEL',
	#tag : 'Nodes'
}

{ #category : 'accessing' }
FEELFilterNode >> children [

	^ {
		  target.
		  condition }
]

{ #category : 'accessing' }
FEELFilterNode >> condition [

	^ condition
]

{ #category : 'private' }
FEELFilterNode >> elementAt: aNumber of: aList [
	"The first element has the number 1, and the last one -1."

	| index |
	index := aNumber isIntegral & (aNumber abs <= aList size)
		         ifTrue: [ aNumber asInteger ]
		         ifFalse: [ 0 ].
	index = 0 ifTrue: [
			FEELFailure signal: ('A list with {1} elements has no element {2}' format: {
						 aList size.
						 (FEELType textOf: aNumber) }) ].
	^ aList at: (index negative
			   ifTrue: [ aList size + 1 + index ]
			   ifFalse: [ index ])
]

{ #category : 'evaluating' }
FEELFilterNode >> evaluateIn: aFEELScope [
	"A value that is no list counts as a list with one element. Null has no elements."

	| value list selected |
	value := (target valueIn: aFEELScope) ifNil: [ FEELFailure signal: 'Null has no elements' ].
	list := value feelType isList
		        ifTrue: [ value ]
		        ifFalse: [ { value } ].
	list ifEmpty: [ ^ self evaluateWithoutElementsIn: aFEELScope ].
	selected := OrderedCollection new.
	list do: [ :each |
			| answer |
			answer := condition valueIn: (self scopeFor: each in: aFEELScope).
			(FEELType number includes: answer) ifTrue: [ ^ self elementAt: answer of: list ].
			answer == true ifTrue: [ selected add: each ] ].
	^ selected asArray
]

{ #category : 'private' }
FEELFilterNode >> evaluateWithoutElementsIn: aFEELScope [
	"Look only whether the brackets hold a number."

	| answer |
	answer := aFEELScope run withoutProblems: [ condition valueIn: (self scopeFor: nil in: aFEELScope) ].
	^ (FEELType number includes: answer)
		  ifTrue: [ self elementAt: answer of: #(  ) ]
		  ifFalse: [ #(  ) ]
]

{ #category : 'private' }
FEELFilterNode >> scopeFor: aValue in: aFEELScope [
	"The members of a context are in reach by their names."

	| scope |
	scope := aFEELScope with: 'item' value: aValue.
	^ (FEELType context accepts: aValue)
		  ifTrue: [ scope inner: aValue ]
		  ifFalse: [ scope ]
]

{ #category : 'initialization' }
FEELFilterNode >> setTarget: aNode condition: anotherNode [

	target := aNode.
	condition := anotherNode
]

{ #category : 'accessing' }
FEELFilterNode >> staticType [
	"With a number in the brackets there is one element, and a list otherwise. A path works the same on both."

	^ condition staticType = FEELType number
		  ifTrue: [ target staticType elementType ]
		  ifFalse: [ FEELType listOf: target staticType elementType ]
]

{ #category : 'accessing' }
FEELFilterNode >> target [

	^ target
]
