"
I am a fault of a decision table, for the inputs that my cases describe.

	fault text.
	table runWith: fault example ""shows the fault""

Instance Variables
	cases: an Array of associations from the heading of an input to a cell of FEEL that describes its values. An input that can have any value is not there
	example: a Dictionary from names to values, one of these cases
"
Class {
	#name : 'DMNFault',
	#superclass : 'DMNFinding',
	#instVars : [
		'cases',
		'example'
	],
	#category : 'DMN-Faults',
	#package : 'DMN',
	#tag : 'Faults'
}

{ #category : 'accessing' }
DMNFault >> cases [
	"Associations from the heading of an input to a cell of FEEL."

	^ cases
]

{ #category : 'accessing' }
DMNFault >> example [
	"Inputs that show the fault, for runWith: of the table."

	^ example
]

{ #category : 'accessing' }
DMNFault >> setCases: someAssociations example: aDictionary [

	cases := someAssociations.
	example := aDictionary
]

{ #category : 'accessing' }
DMNFault >> text [

	^ String streamContents: [ :stream |
			  self writeProblemOn: stream.
			  cases ifNotEmpty: [
					  stream << ': '.
					  self writeCasesOn: stream ] ]
]

{ #category : 'accessing' }
DMNFault >> writeCasesOn: aStream [

	cases do: [ :each | aStream << each key << ' ' << each value ] separatedBy: [ aStream << ', ' ]
]

{ #category : 'accessing' }
DMNFault >> writeProblemOn: aStream [

	self subclassResponsibility
]
