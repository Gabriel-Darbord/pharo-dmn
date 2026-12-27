"
I am a test such as x in (1, 2, > 10).

	(FEELParser on: '5 in (1, > 3)') expression

Instance Variables
	operand: a FEELNode
	tests: an Array of FEELTest
"
Class {
	#name : 'FEELMembershipNode',
	#superclass : 'FEELNode',
	#instVars : [
		'operand',
		'tests'
	],
	#category : 'DMN-FEEL-Nodes',
	#package : 'DMN-FEEL',
	#tag : 'Nodes'
}

{ #category : 'analysis' }
FEELMembershipNode >> addConstantsTo: anAxis [

	^ operand isInput and: [ tests allSatisfy: [ :each | each addConstantsTo: anAxis ] ]
]

{ #category : 'accessing' }
FEELMembershipNode >> children [

	^ { operand } , tests
]

{ #category : 'evaluating' }
FEELMembershipNode >> evaluateIn: aFEELScope [

	| value |
	value := operand valueIn: aFEELScope.
	^ (FEELUnaryTests does: value matchAny: tests in: aFEELScope) ifNil: [
		  FEELFailure signal: ('I cannot compare {1} with the tests' format: { (FEELType shortTextOf: value) }) ]
]

{ #category : 'accessing' }
FEELMembershipNode >> operand [

	^ operand
]

{ #category : 'initialization' }
FEELMembershipNode >> setOperand: aNode tests: someTests [

	operand := aNode.
	tests := someTests
]

{ #category : 'accessing' }
FEELMembershipNode >> staticType [

	^ FEELType boolean
]

{ #category : 'accessing' }
FEELMembershipNode >> tests [

	^ tests
]
