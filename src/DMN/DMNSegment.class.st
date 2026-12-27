"
I am a piece of the values of an input. All my values give the same answer in each cell, so one of them stands for all.

I am a single value, or everything between two neighbours.

Instance Variables
	value: a value of mine
	low, high: the values around me, or nil where nothing stands. For a single value, both are this value
"
Class {
	#name : 'DMNSegment',
	#superclass : 'Object',
	#instVars : [
		'value',
		'low',
		'high'
	],
	#category : 'DMN-Faults',
	#package : 'DMN',
	#tag : 'Faults'
}

{ #category : 'instance creation' }
DMNSegment class >> from: lowValue to: highValue with: aValue [
	"The low and the high value do not belong to me. The third one does."

	^ self new
		  setValue: aValue from: lowValue to: highValue;
		  yourself
]

{ #category : 'instance creation' }
DMNSegment class >> point: aValue [

	^ self new
		  setValue: aValue from: aValue to: aValue;
		  yourself
]

{ #category : 'accessing' }
DMNSegment >> high [

	^ high
]

{ #category : 'testing' }
DMNSegment >> isPoint [
	"Say whether I am a single value. Null is one too."

	^ value == low
]

{ #category : 'accessing' }
DMNSegment >> low [

	^ low
]

{ #category : 'initialization' }
DMNSegment >> setValue: aValue from: lowValue to: highValue [

	value := aValue.
	low := lowValue.
	high := highValue
]

{ #category : 'testing' }
DMNSegment >> touches: aDMNSegment [
	"Say whether the other piece begins where I end, with no value between us."

	^ high isNotNil and: [ high = aDMNSegment low and: [ self isPoint or: [ aDMNSegment isPoint ] ] ]
]

{ #category : 'accessing' }
DMNSegment >> value [

	^ value
]
