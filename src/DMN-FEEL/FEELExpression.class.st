"
I am one expression with the values of its names. A name can hold spaces: I know the names that I have a value for.

	expression := FEEL expression: 'Monthly Salary * 12'.
	expression at: 'Monthly Salary' put: 2500.
	expression value ""30000""

An error in the text signals a FEELSyntaxError. An error during the run gives nil, as the standard says, and I keep the reason:

	(FEEL expression: '1 / 0') value; problems

Instance Variables
	source: a String
	bindings: a Dictionary from the names to their values
	limits: a FEELLimits
	now: the time that now() answers, or nil for the time of the run
	run: the last FEELRun, or nil
"
Class {
	#name : 'FEELExpression',
	#superclass : 'Object',
	#instVars : [
		'source',
		'bindings',
		'limits',
		'now',
		'run'
	],
	#category : 'DMN-FEEL-Running',
	#package : 'DMN-FEEL',
	#tag : 'Running'
}

{ #category : 'instance creation' }
FEELExpression class >> on: aString [

	^ self new setSource: aString
]

{ #category : 'accessing' }
FEELExpression >> at: aName put: anObject [
	"Give the name a value: a number, a string, a boolean, a collection, a dictionary, a date, a time, a duration or a FEELFunction. My limits hold for this work too, so set them before."

	bindings at: (FEELNames normalize: aName) put: ((FEELRun limits: limits) feelValueOf: anObject).
	^ anObject
]

{ #category : 'private' }
FEELExpression >> evaluate: aBlock [

	| node |
	node := aBlock value: (FEELParser on: source names: (FEELNames types: (bindings collect: [ :each | each feelType ]))).
	run := FEELRun limits: limits.
	now ifNotNil: [ run now: now ].
	^ run activeDo: [ node valueIn: (FEELScope run: run bindings: bindings) ]
]

{ #category : 'initialization' }
FEELExpression >> initialize [

	super initialize.
	bindings := Dictionary new.
	limits := FEELLimits new
]

{ #category : 'accessing' }
FEELExpression >> limits [

	^ limits
]

{ #category : 'accessing' }
FEELExpression >> limits: aFEELLimits [

	limits := aFEELLimits
]

{ #category : 'accessing' }
FEELExpression >> now: aDateAndTime [
	"Set what now() and today() answer."

	now := aDateAndTime
]

{ #category : 'printing' }
FEELExpression >> printOn: aStream [

	super printOn: aStream.
	aStream
		nextPut: $(;
		nextPutAll: ((source ifNil: [ '' ]) truncateTo: 100);
		nextPut: $)
]

{ #category : 'accessing' }
FEELExpression >> problems [
	"Answer the reasons why parts of the last run were null."

	^ run ifNil: [ #(  ) ] ifNotNil: [ run problems ]
]

{ #category : 'initialization' }
FEELExpression >> setSource: aString [

	source := aString
]

{ #category : 'accessing' }
FEELExpression >> source [

	^ source
]

{ #category : 'evaluating' }
FEELExpression >> test: anObject [
	"Read me as a cell of a decision table, and say whether the object passes. Answer nil where FEEL has no answer."

	self at: '?' put: anObject.
	^ self evaluate: [ :parser | parser unaryTests ]
]

{ #category : 'evaluating' }
FEELExpression >> value [

	^ self evaluate: [ :parser | parser expression ]
]
