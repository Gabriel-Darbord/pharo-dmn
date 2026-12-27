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

	(self isRange: aValue) ifTrue: [ ^ self does: anInput matchRange: aValue ].
	aValue feelType isList ifFalse: [ ^ FEELType is: anInput equalTo: aValue ].
	(anInput feelType isList and: [ FEELType is: anInput sameAs: aValue ]) ifTrue: [ ^ true ].
	FEELRun countSteps: aValue size.
	^ aValue anySatisfy: [ :each |
			  (self isRange: each)
				  ifTrue: [ (self does: anInput matchRange: each) == true ]
				  ifFalse: [ FEELType is: anInput sameAs: each ] ]
]

{ #category : 'evaluating' }
FEELTest class >> does: anInput matchRange: aRange [
	"A range is in no other range, because ranges have no order. It can only be the same one."

	(self isRange: anInput) ifFalse: [ ^ aRange includes: anInput ].
	^ (FEELType is: anInput equalTo: aRange) == true ifTrue: [ true ]
]

{ #category : 'evaluating' }
FEELTest class >> isRange: aValue [

	^ FEELType range includes: aValue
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
	"Answer true, false or nil. A condition, such as ? > 2 or x > 2, is the answer itself, unless the input is a boolean to compare with. A constant is no condition: the cell true asks whether the input is true. A range without a value, such as [1..null], has no answer."

	| value |
	value := expression valueIn: aFEELScope.
	((FEELType boolean includes: value) and: [ expression isConstant not ]) ifTrue: [
		(usesInput or: [ (FEELType boolean includes: anInput) not ]) ifTrue: [ ^ value ] ].
	(value isNil and: [ usesInput or: [ expression isRange ] ]) ifTrue: [ ^ nil ].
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
