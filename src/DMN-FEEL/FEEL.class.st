"
I am the short way to FEEL, the expression language of the standard DMN.

	FEEL evaluate: 'sum(for i in 1..4 return i ** 2)'. ""30""
	FEEL evaluate: 'if Age >= 18 then ""adult"" else ""minor""' with: { 'Age' -> 20 }. ""'adult'""
	FEEL does: 7 match: '[1..5], > 6'. ""true""

For the reasons of a null, for limits and for a clock of your own, see FEELExpression.
"
Class {
	#name : 'FEEL',
	#superclass : 'Object',
	#category : 'DMN-FEEL-Running',
	#package : 'DMN-FEEL',
	#tag : 'Running'
}

{ #category : 'evaluating' }
FEEL class >> does: anObject match: aString [
	"The text is a cell of a decision table, such as [1..5] or not(3, 4). Answer true, false, or nil where FEEL has no answer."

	^ (self expression: aString) test: anObject
]

{ #category : 'evaluating' }
FEEL class >> evaluate: aString [

	^ (self expression: aString) value
]

{ #category : 'evaluating' }
FEEL class >> evaluate: aString with: someAssociations [
	"Each association goes from a name to its value. A dictionary is fine too."

	| expression |
	expression := self expression: aString.
	someAssociations asDictionary keysAndValuesDo: [ :name :value | expression at: name put: value ].
	^ expression value
]

{ #category : 'evaluating' }
FEEL class >> expression: aString [

	^ FEELExpression on: aString
]
