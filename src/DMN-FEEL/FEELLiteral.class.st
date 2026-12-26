"
I am a value that is written in the expression, such as 12, ""text"", true or @""2026-12-25"".

	(FEELParser on: '12') expression value
"
Class {
	#name : 'FEELLiteral',
	#superclass : 'FEELNode',
	#instVars : [
		'value'
	],
	#category : 'DMN-FEEL-Nodes',
	#package : 'DMN-FEEL',
	#tag : 'Nodes'
}

{ #category : 'evaluating' }
FEELLiteral >> evaluateIn: aFEELScope [

	^ value
]

{ #category : 'analysis' }
FEELLiteral >> isConstant [

	^ true
]

{ #category : 'testing' }
FEELLiteral >> isPlainValue [

	^ true
]

{ #category : 'initialization' }
FEELLiteral >> setValue: aValue [

	value := aValue
]

{ #category : 'accessing' }
FEELLiteral >> staticType [

	^ value ifNil: [ FEELType any ] ifNotNil: [ value feelType ]
]

{ #category : 'accessing' }
FEELLiteral >> value [

	^ value
]
