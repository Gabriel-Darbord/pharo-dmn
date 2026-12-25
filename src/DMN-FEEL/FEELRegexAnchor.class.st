"
I match the start or the end of the text, and of each line with the flag m.

	(FEELRegexParser on: '^a$' flags: '') regex
"
Class {
	#name : 'FEELRegexAnchor',
	#superclass : 'FEELRegexNode',
	#instVars : [
		'isStart'
	],
	#category : 'DMN-FEEL-Patterns',
	#package : 'DMN-FEEL',
	#tag : 'Patterns'
}

{ #category : 'testing' }
FEELRegexAnchor >> isEnd: index of: aMatcher [

	index > aMatcher input size ifTrue: [ ^ true ].
	^ aMatcher regex isMultiline and: [ (aMatcher input at: index) = Character lf ]
]

{ #category : 'testing' }
FEELRegexAnchor >> isStart: index of: aMatcher [
	"The place after a line end at the very end of the text starts no line."

	index = 1 ifTrue: [ ^ true ].
	^ aMatcher regex isMultiline and: [ index <= aMatcher input size and: [ (aMatcher input at: index - 1) = Character lf ] ]
]

{ #category : 'matching' }
FEELRegexAnchor >> match: aMatcher at: index then: aBlock [

	^ (isStart
		   ifTrue: [ self isStart: index of: aMatcher ]
		   ifFalse: [ self isEnd: index of: aMatcher ]) and: [ aBlock value: index ]
]

{ #category : 'initialization' }
FEELRegexAnchor >> setIsStart: aBoolean [

	isStart := aBoolean
]
