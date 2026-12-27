"
I am one evaluation: I count the work against the FEELLimits, I keep the problems, and I hold the clock, so that now() answers the same time everywhere in the run.

	run := FEELRun new.
	(FEEL expression: '1 / 0') valueIn: run.
	run problems

While I evaluate, I am the FEELActiveRun, so that the types count the values that they compare and print with me.

Instance Variables
	limits: a FEELLimits
	steps: an Integer, the steps taken so far
	depth: an Integer, the calls that are open
	problems: an OrderedCollection of FEELProblem
	now: a FEELDateAndTime, or nil when nobody asked for the time
	library: a FEELLibrary
	place: the element of a model that runs now, or nil. The problems tell it
"
Class {
	#name : 'FEELRun',
	#superclass : 'Object',
	#instVars : [
		'limits',
		'steps',
		'depth',
		'problems',
		'now',
		'library',
		'place'
	],
	#category : 'DMN-FEEL-Running',
	#package : 'DMN-FEEL',
	#tag : 'Running'
}

{ #category : 'limits' }
FEELRun class >> activeDo: aBlock [
	"Run the block in the active run. Without one, a new run with the usual limits counts the work."

	^ FEELActiveRun value ifNil: [ self new activeDo: aBlock ] ifNotNil: [ aBlock value ]
]

{ #category : 'limits' }
FEELRun class >> countSteps: anInteger [
	"Count the work of a value that knows no run. Outside of a run nobody counts."

	FEELActiveRun value ifNotNil: [ :run | run steps: anInteger ]
]

{ #category : 'instance creation' }
FEELRun class >> limits: aFEELLimits [

	^ self new
		  limits: aFEELLimits;
		  yourself
]

{ #category : 'limits' }
FEELRun >> activeDo: aBlock [
	"Run the block, and count the work of the values in it as mine."

	^ FEELActiveRun value == self
		  ifTrue: [ aBlock value ]
		  ifFalse: [ FEELActiveRun value: self during: aBlock ]
]

{ #category : 'problems' }
FEELRun >> addProblem: aFEELProblem [
	"Keep the first ones: a problem in a large loop comes again and again."

	problems size < 1000 ifTrue: [ problems add: (aFEELProblem place: place) ]
]

{ #category : 'limits' }
FEELRun >> feelValueOf: anObject [
	"Answer the value of FEEL for an object that the program gives me. It may be the value of another run and share its parts, so I count the work."

	^ self activeDo: [ anObject asFEELValue ]
]

{ #category : 'initialization' }
FEELRun >> initialize [

	super initialize.
	limits := FEELLimits new.
	steps := 0.
	depth := 0.
	problems := OrderedCollection new
]

{ #category : 'accessing' }
FEELRun >> library [

	^ library ifNil: [ library := FEELLibrary on: self ]
]

{ #category : 'accessing' }
FEELRun >> limits [

	^ limits
]

{ #category : 'accessing' }
FEELRun >> limits: aFEELLimits [

	limits := aFEELLimits
]

{ #category : 'limits' }
FEELRun >> nested: aBlock [
	"Run the block one call deeper."

	depth >= limits depth ifTrue: [
		FEELLimitExceeded signal: ('The run made more than {1} calls inside of each other' format: { limits depth }) ].
	depth := depth + 1.
	^ [ self activeDo: aBlock ] ensure: [ depth := depth - 1 ]
]

{ #category : 'accessing' }
FEELRun >> now [

	^ now ifNil: [ now := FEELDateAndTime now ]
]

{ #category : 'accessing' }
FEELRun >> now: aDateAndTime [
	"Set the clock of the run, for a test that must give the same answer every day."

	now := aDateAndTime asFEELValue
]

{ #category : 'accessing' }
FEELRun >> place [
	"The element of a model that runs now, or nil."

	^ place
]

{ #category : 'accessing' }
FEELRun >> problems [

	^ problems
]

{ #category : 'limits' }
FEELRun >> read: aString [
	"Count the work of going through a string."

	self steps: aString size // 4.
	^ aString
]

{ #category : 'limits' }
FEELRun >> step [

	self steps: 1
]

{ #category : 'accessing' }
FEELRun >> steps [

	^ steps
]

{ #category : 'limits' }
FEELRun >> steps: anInteger [
	"Count some work before it is done."

	steps := steps + anInteger.
	steps > limits steps ifTrue: [ FEELLimitExceeded signal: ('The run took more than {1} steps' format: { limits steps }) ]
]

{ #category : 'problems' }
FEELRun >> within: anElement do: aBlock [
	"Run the block for an element of a model. The problems tell this element."

	| outer |
	outer := place.
	place := anElement.
	^ aBlock ensure: [ place := outer ]
]

{ #category : 'problems' }
FEELRun >> withoutProblems: aBlock [
	"Forget the problems of something that was only tried."

	| size |
	size := problems size.
	^ aBlock ensure: [ [ problems size > size ] whileTrue: [ problems removeLast ] ]
]

{ #category : 'limits' }
FEELRun >> written: aString [
	"Count the memory of a new string."

	self steps: aString size // 4.
	^ aString
]
