"
I am a case that no rule covers.
"
Class {
	#name : 'DMNGap',
	#superclass : 'DMNFault',
	#category : 'DMN-Faults',
	#package : 'DMN',
	#tag : 'Faults'
}

{ #category : 'testing' }
DMNGap >> isGap [

	^ true
]

{ #category : 'printing' }
DMNGap >> writeProblemOn: aStream [

	aStream << 'no rule covers'.
	cases ifEmpty: [ aStream << ' any case' ]
]
