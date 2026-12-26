"
I am one of the tests in a cell of a decision table, or after the operator in. The tested value has the name ?.

	(FEELParser on: '> 10') unaryTests tests first

Instance Variables
	expression: a FEELNode
	usesInput: whether the expression has a ? in it. Its value then is the answer itself
"
Class {
	#name : 'FEELTest',
	#superclass : 'FEELNode',
	#instVars : [
		'expression',
		'usesInput'
	],
	#category : 'DMN-FEEL-Nodes',
	#package : 'DMN-FEEL',
	#tag : 'Nodes'
}

{ #category : 'evaluating' }
FEELTest class >> does: anInput match: aValue [
	"Say whether the input is the value, or belongs to the range, or stands in the list. Answer nil when they cannot be compared."

	(FEELRangeType default includes: aValue) ifTrue: [
			^ (FEELRangeType default includes: anInput)
				  ifTrue: [ FEELType is: anInput equalTo: aValue ]
				  ifFalse: [ aValue includes: anInput ] ].
	aValue feelType isList ifFalse: [ ^ FEELType is: anInput equalTo: aValue ].
	(anInput feelType isList and: [ FEELType is: anInput sameAs: aValue ]) ifTrue: [ ^ true ].
	^ aValue anySatisfy: [ :each |
			  (FEELRangeType default includes: each)
				  ifTrue: [ (each includes: anInput) == true ]
				  ifFalse: [ FEELType is: anInput sameAs: each ] ]
]

{ #category : 'analysis' }
FEELTest >> addConstantsTo: anAxis [

	usesInput ifTrue: [ ^ expression addConstantsTo: anAxis ].
	expression isConstant ifFalse: [ ^ false ].
	anAxis addConstant: expression.
	^ true
]

{ #category : 'accessing' }
FEELTest >> children [

	^ { expression }
]

{ #category : 'evaluating' }
FEELTest >> does: anInput matchIn: aFEELScope [
	"Answer true, false or nil. A condition, such as ? > 2 or x > 2, is the answer itself, unless the input is a boolean to compare with. A constant is no condition: the cell true asks whether the input is true."

	| value |
	value := expression valueIn: aFEELScope.
	((FEELType boolean includes: value) and: [ expression isConstant not ]) ifTrue: [
		(usesInput or: [ (FEELType boolean includes: anInput) not ]) ifTrue: [ ^ value ] ].
	(usesInput and: [ value isNil ]) ifTrue: [ ^ nil ].
	^ self class does: anInput match: value
]

{ #category : 'accessing' }
FEELTest >> expression [

	^ expression
]

{ #category : 'initialization' }
FEELTest >> setExpression: aNode usesInput: aBoolean [

	expression := aNode.
	usesInput := aBoolean
]

{ #category : 'accessing' }
FEELTest >> usesInput [

	^ usesInput
]
