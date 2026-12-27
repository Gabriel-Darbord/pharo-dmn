"
I am something that DMNAnalysis says about a decision table: a DMNFault, or a DMNDoubt where it cannot tell.

Instance Variables
	table: the DMNDecisionTable
"
Class {
	#name : 'DMNFinding',
	#superclass : 'Object',
	#instVars : [
		'table'
	],
	#category : 'DMN-Faults',
	#package : 'DMN',
	#tag : 'Faults'
}

{ #category : 'testing' }
DMNFinding >> isGap [

	^ false
]

{ #category : 'printing' }
DMNFinding >> printOn: aStream [

	aStream
		<< self class name;
		<< '(';
		<< self text;
		<< ')'
]

{ #category : 'accessing' }
DMNFinding >> table [

	^ table
]

{ #category : 'accessing' }
DMNFinding >> table: aDMNDecisionTable [

	table := aDMNDecisionTable
]

{ #category : 'accessing' }
DMNFinding >> text [
	"Answer one line that tells what I found."

	^ self subclassResponsibility
]
