"
I match one of my choices, the first that lets the rest match.

	(FEELRegexParser on: 'a|b' flags: '') regex
"
Class {
	#name : 'FEELRegexChoice',
	#superclass : 'FEELRegexNode',
	#instVars : [
		'choices'
	],
	#category : 'DMN-FEEL-Patterns',
	#package : 'DMN-FEEL',
	#tag : 'Patterns'
}

{ #category : 'matching' }
FEELRegexChoice >> match: aMatcher at: index then: aBlock [

	aMatcher run step.
	^ choices anySatisfy: [ :each | each match: aMatcher at: index then: aBlock ]
]

{ #category : 'initialization' }
FEELRegexChoice >> setChoices: someNodes [

	choices := someNodes
]
