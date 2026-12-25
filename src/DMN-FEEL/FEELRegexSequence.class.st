"
I match my parts one after the other.

	(FEELRegexParser on: 'ab' flags: '') regex
"
Class {
	#name : 'FEELRegexSequence',
	#superclass : 'FEELRegexNode',
	#instVars : [
		'parts'
	],
	#category : 'DMN-FEEL-Patterns',
	#package : 'DMN-FEEL',
	#tag : 'Patterns'
}

{ #category : 'matching' }
FEELRegexSequence >> match: aMatcher at: index then: aBlock [

	^ self
		  match: aMatcher
		  from: 1
		  at: index
		  then: aBlock
]

{ #category : 'private' }
FEELRegexSequence >> match: aMatcher from: number at: index then: aBlock [

	number > parts size ifTrue: [ ^ aBlock value: index ].
	^ (parts at: number) match: aMatcher at: index then: [ :next |
			  self
				  match: aMatcher
				  from: number + 1
				  at: next
				  then: aBlock ]
]

{ #category : 'initialization' }
FEELRegexSequence >> setParts: someNodes [

	parts := someNodes
]
