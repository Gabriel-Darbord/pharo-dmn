"
I ask an expression for true or false. A boxed expression is stricter than a text of FEEL: when its condition gives another value, the whole expression gives null. I stand in for the condition where FEEL evaluates it.

	DMNCondition on: aDMNExpression.
	DMNCondition orNumberOn: aDMNExpression

Instance Variables
	expression: a DMNExpression
	allowsNumber: whether a number is right too, as in a filter
"
Class {
	#name : 'DMNCondition',
	#superclass : 'Object',
	#instVars : [
		'expression',
		'allowsNumber'
	],
	#category : 'DMN-Expressions',
	#package : 'DMN',
	#tag : 'Expressions'
}

{ #category : 'instance creation' }
DMNCondition class >> on: aDMNExpression [

	^ self new setExpression: aDMNExpression allowsNumber: false
]

{ #category : 'instance creation' }
DMNCondition class >> orNumberOn: aDMNExpression [

	^ self new setExpression: aDMNExpression allowsNumber: true
]

{ #category : 'initialization' }
DMNCondition >> setExpression: aDMNExpression allowsNumber: aBoolean [

	expression := aDMNExpression.
	allowsNumber := aBoolean
]

{ #category : 'accessing' }
DMNCondition >> staticType [

	^ expression staticType
]

{ #category : 'accessing' }
DMNCondition >> text [

	^ expression text
]

{ #category : 'evaluating' }
DMNCondition >> valueIn: aFEELScope [
	"Null counts as false, as it does everywhere in FEEL."

	| value |
	value := expression valueIn: aFEELScope.
	(value isNil or: [ (FEELType boolean includes: value) or: [ allowsNumber and: [ FEELType number includes: value ] ] ]) ifTrue: [
		^ value ].
	^ FEELFailure signal: ('The condition gives {1}, and that is neither true nor false' format: { (FEELType shortTextOf: value) })
]
