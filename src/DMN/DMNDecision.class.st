"
I am a decision. My expression gives my value from the values of the nodes that I require.

	(model decisionNamed: 'Approval') expression

Instance Variables
	expression: a DMNExpression, or nil when the model leaves the decision open
	question, allowedAnswers: a String for people, or nil
"
Class {
	#name : 'DMNDecision',
	#superclass : 'DMNNode',
	#instVars : [
		'expression',
		'question',
		'allowedAnswers'
	],
	#category : 'DMN-Model',
	#package : 'DMN',
	#tag : 'Model'
}

{ #category : 'accessing' }
DMNDecision class >> kind [

	^ 'decision'
]

{ #category : 'accessing' }
DMNDecision >> allowedAnswers [

	^ allowedAnswers
]

{ #category : 'accessing' }
DMNDecision >> allowedAnswers: aString [

	allowedAnswers := aString
]

{ #category : 'enumerating' }
DMNDecision >> children [

	^ expression ifNil: [ #(  ) ] ifNotNil: [ { expression } ]
]

{ #category : 'compiling' }
DMNDecision >> compileWith: aDMNCompiler [

	super compileWith: aDMNCompiler.
	expression ifNotNil: [ expression compileWith: aDMNCompiler names: self names ]
]

{ #category : 'accessing' }
DMNDecision >> expression [

	^ expression
]

{ #category : 'accessing' }
DMNDecision >> expression: anObject [
	"Take a DMNExpression, or a text of FEEL."

	expression := self own: anObject asDMNExpression.
	self changed
]

{ #category : 'testing' }
DMNDecision >> isDecision [

	^ true
]

{ #category : 'accessing' }
DMNDecision >> question [

	^ question
]

{ #category : 'accessing' }
DMNDecision >> question: aString [

	question := aString
]

{ #category : 'accessing' }
DMNDecision >> staticType [

	^ (self type isAny and: [ expression isNotNil ])
		  ifTrue: [ expression staticType ]
		  ifFalse: [ self type ]
]

{ #category : 'accessing' }
DMNDecision >> tables [
	"The decision tables that are a part of me."

	| tables |
	tables := OrderedCollection new.
	self allElementsDo: [ :each | each isDecisionTable ifTrue: [ tables add: each ] ].
	^ tables
]

{ #category : 'evaluating' }
DMNDecision >> valueIn: aDMNRun [

	self compile.
	expression ifNil: [
			aDMNRun addProblem: (FEELProblem text: 'The model does not say how to decide').
			^ nil ].
	^ self convert: (expression valueIn: (self scopeIn: aDMNRun)) in: aDMNRun
]
