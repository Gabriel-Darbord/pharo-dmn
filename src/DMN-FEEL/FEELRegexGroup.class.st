"
I match my part, and remember where it stands.

	(FEELRegexParser on: '(a)' flags: '') regex
"
Class {
	#name : 'FEELRegexGroup',
	#superclass : 'FEELRegexNode',
	#instVars : [
		'part',
		'number'
	],
	#category : 'DMN-FEEL-Patterns',
	#package : 'DMN-FEEL',
	#tag : 'Patterns'
}

{ #category : 'matching' }
FEELRegexGroup >> match: aMatcher at: index then: aBlock [

	^ part match: aMatcher at: index then: [ :next |
			  aMatcher
				  keep: number
				  from: index
				  to: next
				  while: [ aBlock value: next ] ]
]

{ #category : 'initialization' }
FEELRegexGroup >> setPart: aNode number: anInteger [

	part := aNode.
	number := anInteger
]
