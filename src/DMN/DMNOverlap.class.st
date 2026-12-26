"
I am a case that two rules cover, where the hit policy allows only one of them.

Instance Variables
	rules: the two DMNRule
"
Class {
	#name : 'DMNOverlap',
	#superclass : 'DMNFault',
	#instVars : [
		'rules'
	],
	#category : 'DMN-Faults',
	#package : 'DMN',
	#tag : 'Faults'
}

{ #category : 'accessing' }
DMNOverlap >> rules [

	^ rules
]

{ #category : 'accessing' }
DMNOverlap >> rules: twoRules [

	rules := twoRules
]

{ #category : 'accessing' }
DMNOverlap >> writeProblemOn: aStream [

	aStream << ('rules {1} and {2} overlap' format: (rules collect: [ :each | each number ])).
	cases ifEmpty: [ aStream << ' in every case' ]
]
