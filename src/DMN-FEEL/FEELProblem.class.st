"
I say why a part of an expression gave null.

	expression := FEEL expression: '1 + ""a""'.
	expression value.
	expression problems first text ""'I cannot add with 1 and """"a""""'""

Instance Variables
	text: the reason
	source: the text of the whole expression, or nil
	start, stop: the part of the source that gave null
"
Class {
	#name : 'FEELProblem',
	#superclass : 'Object',
	#instVars : [
		'text',
		'source',
		'start',
		'stop',
		'place'
	],
	#category : 'DMN-FEEL-Running',
	#package : 'DMN-FEEL',
	#tag : 'Running'
}

{ #category : 'instance creation' }
FEELProblem class >> text: aString [

	^ self
		  text: aString
		  source: nil
		  from: nil
		  to: nil
]

{ #category : 'instance creation' }
FEELProblem class >> text: aString source: anotherString from: start to: stop [

	^ self new
		  setText: aString
		  source: anotherString
		  from: start
		  to: stop
]

{ #category : 'accessing' }
FEELProblem >> part [
	"The part of the expression that gave null, or nil."

	^ source ifNotNil: [ source copyFrom: start to: stop ]
]

{ #category : 'accessing' }
FEELProblem >> place [
	"The element of the model where I happened, or nil for an expression on its own."

	^ place
]

{ #category : 'accessing' }
FEELProblem >> place: anObject [
	"Keep the first place: the problem happened there."

	place ifNil: [ place := anObject ]
]

{ #category : 'printing' }
FEELProblem >> printOn: aStream [

	place ifNotNil: [
			aStream
				nextPutAll: place path;
				nextPutAll: ': ' ].
	aStream nextPutAll: text.
	source ifNotNil: [
			aStream
				nextPutAll: ', in ';
				nextPutAll: (self part trimBoth truncateTo: 100) ]
]

{ #category : 'initialization' }
FEELProblem >> setText: aString source: anotherString from: startIndex to: stopIndex [

	text := aString.
	source := anotherString.
	start := startIndex.
	stop := stopIndex
]

{ #category : 'accessing' }
FEELProblem >> source [

	^ source
]

{ #category : 'accessing' }
FEELProblem >> start [

	^ start
]

{ #category : 'accessing' }
FEELProblem >> stop [

	^ stop
]

{ #category : 'accessing' }
FEELProblem >> text [

	^ text
]
