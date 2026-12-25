"
I say how much work a run may do. A model from a stranger may never end, or may ask for more memory than there is, so a run stops with a FEELLimitExceeded when it goes over me.

	(FEEL expression: 'count(for i in 1..1000000 return i)') limits: (FEELLimits new steps: 1000); value

Instance Variables
	steps: how many parts of expressions a run may evaluate. An element of a list and four characters of a string count as one step too
	depth: how many calls of functions may be open at the same time
"
Class {
	#name : 'FEELLimits',
	#superclass : 'Object',
	#instVars : [
		'steps',
		'depth'
	],
	#category : 'DMN-FEEL-Running',
	#package : 'DMN-FEEL',
	#tag : 'Running'
}

{ #category : 'accessing' }
FEELLimits >> depth [

	^ depth
]

{ #category : 'accessing' }
FEELLimits >> depth: anInteger [

	depth := anInteger
]

{ #category : 'initialization' }
FEELLimits >> initialize [

	super initialize.
	steps := 10000000.
	depth := 500
]

{ #category : 'accessing' }
FEELLimits >> steps [

	^ steps
]

{ #category : 'accessing' }
FEELLimits >> steps: anInteger [

	steps := anInteger
]
