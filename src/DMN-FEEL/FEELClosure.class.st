"
I am a function that is written in FEEL. I see the names of the place where I was made.

	FEEL evaluate: 'function(a, b) a + b'

Instance Variables
	body: a FEELNode
	scope: the FEELScope where I was made
"
Class {
	#name : 'FEELClosure',
	#superclass : 'FEELFunction',
	#instVars : [
		'body',
		'scope'
	],
	#category : 'DMN-FEEL-Functions',
	#package : 'DMN-FEEL',
	#tag : 'Functions'
}

{ #category : 'private' }
FEELClosure >> evaluate: someValues in: aFEELRun [

	| bindings |
	bindings := Dictionary new.
	parameters with: someValues do: [ :parameter :value | bindings at: parameter put: value ].
	^ resultType coerce: (body valueIn: (scope inner: bindings)) in: aFEELRun
]

{ #category : 'initialization' }
FEELClosure >> setBody: aFEELNode scope: aFEELScope [

	body := aFEELNode.
	scope := aFEELScope
]
