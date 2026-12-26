"
I tell what an analysis could not decide, and why.

Instance Variables
	text: a String
"
Class {
	#name : 'DMNDoubt',
	#superclass : 'DMNFinding',
	#instVars : [
		'text'
	],
	#category : 'DMN-Faults',
	#package : 'DMN',
	#tag : 'Faults'
}

{ #category : 'accessing' }
DMNDoubt >> text [

	^ text
]

{ #category : 'accessing' }
DMNDoubt >> text: aString [

	text := aString
]
