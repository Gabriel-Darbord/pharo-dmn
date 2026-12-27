"
I am a part of an expression. I answer my value in a scope. Where the standard gives null because of an error, I tell the run why.

	(FEELParser on: '1 + 2') expression valueIn: (FEELScope run: FEELRun new)

My subclasses write evaluateIn:, and signal a FEELFailure where they have no value.

Instance Variables
	source: the text of the whole expression
	start, stop: the part of the source that I stand for
"
Class {
	#name : 'FEELNode',
	#superclass : 'Object',
	#instVars : [
		'source',
		'start',
		'stop'
	],
	#category : 'DMN-FEEL-Nodes',
	#package : 'DMN-FEEL',
	#tag : 'Nodes'
}

{ #category : 'analysis' }
FEELNode >> addConstantsTo: anAxis [
	"I am a condition of a cell. Give the axis the nodes that my input is compared with, as constants or as bounds, and answer true. Answer false when something else decides too."

	^ self isConstant
]

{ #category : 'enumerating' }
FEELNode >> allNodesDo: aBlock [

	aBlock value: self.
	self children do: [ :each | each allNodesDo: aBlock ]
]

{ #category : 'accessing' }
FEELNode >> children [
	"The nodes right below me."

	^ #(  )
]

{ #category : 'evaluating' }
FEELNode >> evaluateIn: aFEELScope [

	self subclassResponsibility
]

{ #category : 'evaluating' }
FEELNode >> fail: aString in: aFEELScope [

	aFEELScope run addProblem: (FEELProblem
			 text: aString
			 source: source
			 from: start
			 to: stop).
	^ nil
]

{ #category : 'testing' }
FEELNode >> isBroken [
	"Say whether FEEL could not read my text."

	^ false
]

{ #category : 'analysis' }
FEELNode >> isConstant [
	"Say whether my value is the same in every run."

	^ false
]

{ #category : 'analysis' }
FEELNode >> isInput [
	"Say whether I am ?, the value that a cell tests."

	^ false
]

{ #category : 'testing' }
FEELNode >> isPlainValue [
	"Say whether my value stands in the text as it is, as that of 12 or of a call to date with a text does."

	^ false
]

{ #category : 'testing' }
FEELNode >> isRange [

	^ false
]

{ #category : 'testing' }
FEELNode >> isVariable [

	^ false
]

{ #category : 'printing' }
FEELNode >> printOn: aStream [

	super printOn: aStream.
	source ifNotNil: [
			aStream
				nextPut: $(;
				nextPutAll: (self text truncateTo: 100);
				nextPut: $) ]
]

{ #category : 'initialization' }
FEELNode >> setSource: aString from: startIndex to: stopIndex [

	source := aString.
	start := startIndex.
	stop := stopIndex
]

{ #category : 'accessing' }
FEELNode >> source [

	^ source
]

{ #category : 'accessing' }
FEELNode >> start [

	^ start
]

{ #category : 'accessing' }
FEELNode >> staticType [
	"What is known about my type before the run. The parser uses it to find the names after a point."

	^ FEELType any
]

{ #category : 'accessing' }
FEELNode >> stop [

	^ stop
]

{ #category : 'accessing' }
FEELNode >> text [
	"My own part of the source."

	^ source copyFrom: start to: stop
]

{ #category : 'evaluating' }
FEELNode >> valueIn: aFEELScope [
	"Answer my value. An operation that fails gives null, and the run keeps the reason. An error of a function of the program may have no text of its own."

	aFEELScope run step.
	^ [ self evaluateIn: aFEELScope ]
		  on: FEELFailure , ArithmeticError
		  do: [ :failure | self fail: (failure messageText ifEmpty: [ failure class name ]) in: aFEELScope ]
]

{ #category : 'analysis' }
FEELNode >> valuePath [
	"The names that lead to my value, such as Person and Age for Person.Age, or nil when it is computed."

	^ nil
]
