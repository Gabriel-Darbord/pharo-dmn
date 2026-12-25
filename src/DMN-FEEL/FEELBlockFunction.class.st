"
I am a function that runs a block of Pharo. A model cannot make one: only the program gives them.

	FEELFunction named: 'half' parameters: #( 'value' ) do: [ :value | value / 2 ]
"
Class {
	#name : 'FEELBlockFunction',
	#superclass : 'FEELFunction',
	#instVars : [
		'block'
	],
	#category : 'DMN-FEEL-Functions',
	#package : 'DMN-FEEL',
	#tag : 'Functions'
}

{ #category : 'private' }
FEELBlockFunction >> evaluate: someValues in: aFEELRun [

	^ (block valueWithArguments: someValues asArray) asFEELValue
]

{ #category : 'initialization' }
FEELBlockFunction >> setBlock: aBlock [

	block := aBlock
]
