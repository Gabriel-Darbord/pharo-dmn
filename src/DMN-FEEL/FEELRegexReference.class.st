"
I match the same text as a group before me.

	(FEELRegexParser on: '(.)\1' flags: '') regex
"
Class {
	#name : 'FEELRegexReference',
	#superclass : 'FEELRegexNode',
	#instVars : [
		'number'
	],
	#category : 'DMN-FEEL-Patterns',
	#package : 'DMN-FEEL',
	#tag : 'Patterns'
}

{ #category : 'matching' }
FEELRegexReference >> match: aMatcher at: index then: aBlock [
	"A group that has matched nothing gives an empty text."

	| text |
	text := aMatcher textOf: number.
	aMatcher run steps: text size + 1.
	text doWithIndex: [ :each :offset |
			| position |
			position := index + offset - 1.
			position <= aMatcher input size ifFalse: [ ^ false ].
			((FEELRegexCharacters character: each) includes: (aMatcher input at: position) ignoringCase: aMatcher regex ignoresCase)
				ifFalse: [ ^ false ] ].
	^ aBlock value: index + text size
]

{ #category : 'initialization' }
FEELRegexReference >> setNumber: anInteger [

	number := anInteger
]
