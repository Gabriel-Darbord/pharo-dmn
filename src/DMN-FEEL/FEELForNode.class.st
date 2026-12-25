"
I am for ... return. The name partial holds the results so far.

	(FEELParser on: 'for x in 1..5 return x * 2') expression

Instance Variables
	usesPartial: whether the body has the word partial in it. The list of the results so far is only made then
"
Class {
	#name : 'FEELForNode',
	#superclass : 'FEELIterationNode',
	#instVars : [
		'usesPartial'
	],
	#category : 'DMN-FEEL-Nodes',
	#package : 'DMN-FEEL',
	#tag : 'Nodes'
}

{ #category : 'evaluating' }
FEELForNode >> evaluateIn: aFEELScope [

	| results |
	results := OrderedCollection new.
	self scopesIn: aFEELScope from: 1 do: [ :scope |
			| inner |
			inner := scope.
			usesPartial ifTrue: [
					scope run steps: results size.
					inner := scope with: 'partial' value: results asArray ].
			results add: (body valueIn: inner) ].
	^ results asArray
]

{ #category : 'initialization' }
FEELForNode >> setIterators: someIterators body: aNode [

	super setIterators: someIterators body: aNode.
	usesPartial := aNode text includesSubstring: 'partial'
]

{ #category : 'accessing' }
FEELForNode >> staticType [

	^ FEELType listOf: body staticType
]
