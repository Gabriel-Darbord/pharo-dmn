"
I am a business knowledge model or a decision service as a function of FEEL, so that an expression can call it. I look for what the node requires only when I am called: a node may call itself.

	(run valueOf: 'Discount') valueWithArguments: #( 100 )

Instance Variables
	node: a DMNKnowledgeModel or a DMNService
	run: the DMNRun that made me
"
Class {
	#name : 'DMNNodeFunction',
	#superclass : 'FEELFunction',
	#instVars : [
		'node',
		'run'
	],
	#category : 'DMN-Running',
	#package : 'DMN',
	#tag : 'Running'
}

{ #category : 'private' }
DMNNodeFunction >> evaluate: someValues in: aFEELRun [

	^ run within: node do: [ node call: someValues in: run ]
]

{ #category : 'accessing' }
DMNNodeFunction >> node [

	^ node
]

{ #category : 'initialization' }
DMNNodeFunction >> setNode: aDMNNode run: aDMNRun [

	node := aDMNNode.
	run := aDMNRun
]
