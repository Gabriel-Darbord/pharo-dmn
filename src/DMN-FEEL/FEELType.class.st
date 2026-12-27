"
I am a type of FEEL. I say whether a value belongs to me, I convert a value to me where the standard allows it, and I do the operations on my values: comparison, arithmetic, properties and text.

	FEELType number includes: 12 asDecimal. ""true""
	(FEELType listOf: FEELType number) printString. ""'list<number>'""
	(FEELType of: #( 1 2 ) asFEELValue) printString ""'list'""

An operation that has no result signals a FEELFailure, with the reason.
"
Class {
	#name : 'FEELType',
	#superclass : 'Object',
	#classInstVars : [
		'default'
	],
	#category : 'DMN-FEEL-Types',
	#package : 'DMN-FEEL',
	#tag : 'Types'
}

{ #category : 'accessing' }
FEELType class >> any [

	^ FEELAnyType default
]

{ #category : 'accessing' }
FEELType class >> basicTypes [

	^ {
		  self any.
		  self null.
		  self boolean.
		  self number.
		  self string.
		  self date.
		  self time.
		  self dateAndTime.
		  self daysDuration.
		  self monthsDuration }
]

{ #category : 'accessing' }
FEELType class >> boolean [

	^ FEELBooleanType default
]

{ #category : 'instance creation' }
FEELType class >> context [
	"The type of any context."

	^ FEELContextType default
]

{ #category : 'instance creation' }
FEELType class >> contextOf: someAssociations [
	"Each association goes from the name of a member to its type."

	^ FEELContextType members: (OrderedDictionary newFrom: someAssociations)
]

{ #category : 'accessing' }
FEELType class >> date [

	^ FEELDateType default
]

{ #category : 'accessing' }
FEELType class >> dateAndTime [

	^ FEELDateAndTimeType default
]

{ #category : 'accessing' }
FEELType class >> daysDuration [

	^ FEELDaysDurationType default
]

{ #category : 'accessing' }
FEELType class >> default [

	^ default ifNil: [ default := self new ]
]

{ #category : 'printing' }
FEELType class >> expressionOf: aValue [
	"Answer a text with quotes around the strings, as in an expression."

	^ FEELRun activeDo: [ String streamContents: [ :stream | aValue feelType store: aValue on: stream ] ]
]

{ #category : 'accessing' }
FEELType class >> function [
	"The type of any function."

	^ FEELFunctionType default
]

{ #category : 'instance creation' }
FEELType class >> functionFrom: someTypes to: aType [

	^ FEELFunctionType from: someTypes to: aType
]

{ #category : 'operations' }
FEELType class >> is: aValue equalTo: another [
	"Answer nil for two values of different types: FEEL has no answer there."

	| type |
	(aValue isNil or: [ another isNil ]) ifTrue: [ ^ aValue isNil and: [ another isNil ] ].
	type := aValue feelType.
	^ type class = another feelType class ifTrue: [ type is: aValue equalTo: another ]
]

{ #category : 'operations' }
FEELType class >> is: aValue lessThan: another [
	"Answer nil when the two values have no order."

	| type |
	type := aValue feelType.
	^ type class = another feelType class ifTrue: [ type is: aValue lessThan: another ]
]

{ #category : 'operations' }
FEELType class >> is: aValue sameAs: another [
	"Say whether two values are equal, where values of different types are not."

	^ (self is: aValue equalTo: another) == true
]

{ #category : 'instance creation' }
FEELType class >> list [
	"The type of any list."

	^ FEELListType default
]

{ #category : 'instance creation' }
FEELType class >> listOf: aType [

	^ FEELListType of: aType
]

{ #category : 'accessing' }
FEELType class >> monthsDuration [

	^ FEELMonthsDurationType default
]

{ #category : 'accessing' }
FEELType class >> named: aName [
	"Answer the basic type with this name, or nil. The standard once wrote dateTime, dayTimeDuration and yearMonthDuration, and some models still do."

	aName = 'dateTime' ifTrue: [ ^ self dateAndTime ].
	aName = 'dayTimeDuration' ifTrue: [ ^ self daysDuration ].
	aName = 'yearMonthDuration' ifTrue: [ ^ self monthsDuration ].
	aName = 'days and time duration' ifTrue: [ ^ self daysDuration ].
	aName = 'context' ifTrue: [ ^ self context ].
	aName = 'list' ifTrue: [ ^ self list ].
	^ self basicTypes detect: [ :each | each name = aName ] ifNone: [ nil ]
]

{ #category : 'accessing' }
FEELType class >> names [
	"The names that the grammar knows, where one that starts like another comes first."

	^ #( 'days and time duration' 'years and months duration' 'date and time' 'date' 'time' 'number' 'string' 'boolean' 'Any' 'Null'
	     'dateTime' 'dayTimeDuration' 'yearMonthDuration' 'context' 'list' )
]

{ #category : 'accessing' }
FEELType class >> null [

	^ FEELNullType default
]

{ #category : 'accessing' }
FEELType class >> number [

	^ FEELNumberType default
]

{ #category : 'accessing' }
FEELType class >> of: aValue [

	^ aValue feelType
]

{ #category : 'accessing' }
FEELType class >> range [
	"The type of any range."

	^ FEELRangeType default
]

{ #category : 'instance creation' }
FEELType class >> rangeOf: aType [

	^ FEELRangeType of: aType
]

{ #category : 'printing' }
FEELType class >> shortTextOf: aValue [
	"Answer a text for a message to a person. It stops after some characters, because a value may be large."

	^ String streamContents: [ :stream | aValue feelType store: aValue on: stream ] limitedTo: 60
]

{ #category : 'accessing' }
FEELType class >> string [

	^ FEELStringType default
]

{ #category : 'printing' }
FEELType class >> textOf: aValue [
	"Answer the text that string() answers."

	^ FEELRun activeDo: [ String streamContents: [ :stream | aValue feelType print: aValue on: stream ] ]
]

{ #category : 'accessing' }
FEELType class >> time [

	^ FEELTimeType default
]

{ #category : 'comparing' }
FEELType >> = anObject [

	^ self class = anObject class
]

{ #category : 'converting' }
FEELType >> accepts: aValue [
	"Say whether the value needs no conversion."

	^ self includes: aValue
]

{ #category : 'operations' }
FEELType >> add: left with: right [

	^ self noResultOf: 'add' with: left and: right
]

{ #category : 'analysis' }
FEELType >> allTests [
	"The FEELUnaryTests that a model adds to a type. My own values need no test."

	^ #(  )
]

{ #category : 'analysis' }
FEELType >> anyValue [

	^ self valueAt: 0 like: nil
]

{ #category : 'converting' }
FEELType >> coerce: aValue [
	"Answer the value as one of mine, or signal a FEELFailure."

	^ self coerce: aValue in: nil
]

{ #category : 'converting' }
FEELType >> coerce: aValue in: aFEELRun [
	"Answer the value as one of mine, by the implicit conversions of the standard. Signal a FEELFailure when there is no conversion. The run counts the work of the types that check their values."

	aValue ifNil: [ ^ nil ].
	(self accepts: aValue) ifTrue: [ ^ aValue ].
	(aValue feelType isList and: [ aValue size = 1 ]) ifTrue: [ ^ self coerceElement: aValue first in: aFEELRun ].
	^ self refuse: aValue
]

{ #category : 'converting' }
FEELType >> coerceElement: aValue in: aFEELRun [
	"The value was in a list, alone or not."

	aValue ifNil: [ ^ nil ].
	^ (self accepts: aValue)
		  ifTrue: [ aValue ]
		  ifFalse: [ self refuse: aValue ]
]

{ #category : 'testing' }
FEELType >> conformsTo: aType [

	^ aType isAny or: [ aType structure class = self class ]
]

{ #category : 'operations' }
FEELType >> divide: aValue by: another [

	^ self noResultOf: 'divide' with: aValue and: another
]

{ #category : 'accessing' }
FEELType >> elementType [
	"The type of the elements of my values. A value that is no list counts as a list of itself."

	^ self
]

{ #category : 'analysis' }
FEELType >> finiteValues [
	"All my values, or nil when nobody can list them."

	^ nil
]

{ #category : 'comparing' }
FEELType >> hash [

	^ self class hash
]

{ #category : 'analysis' }
FEELType >> haveOrder: someValues [
	"Say whether the values stand in one order, whatever I compare them with."

	^ someValues allSatisfy: [ :each | (self is: each lessThan: someValues first) isNotNil ]
]

{ #category : 'testing' }
FEELType >> includes: aValue [
	"Say whether the value is an instance of me, for the operator instance of. No type but Null includes null."

	^ aValue isNotNil and: [ aValue feelType conformsTo: self ]
]

{ #category : 'operations' }
FEELType >> is: aValue equalTo: another [

	^ aValue = another
]

{ #category : 'operations' }
FEELType >> is: aValue lessThan: another [
	"Answer nil: most types have no order."

	^ nil
]

{ #category : 'testing' }
FEELType >> isAny [

	^ false
]

{ #category : 'testing' }
FEELType >> isDuration [

	^ false
]

{ #category : 'testing' }
FEELType >> isFunction [

	^ false
]

{ #category : 'analysis' }
FEELType >> isLine [
	"Say whether my values stand on a line, so that a few constants cut it into pieces."

	^ false
]

{ #category : 'testing' }
FEELType >> isList [

	^ false
]

{ #category : 'testing' }
FEELType >> isTemporal [

	^ false
]

{ #category : 'accessing' }
FEELType >> memberNames [
	"The names that may stand after the point. The parser needs them, because they may hold spaces."

	^ #(  )
]

{ #category : 'accessing' }
FEELType >> memberTypeAt: aName [

	^ FEELType any
]

{ #category : 'operations' }
FEELType >> multiply: aValue by: another [

	^ self noResultOf: 'multiply' with: aValue and: another
]

{ #category : 'accessing' }
FEELType >> name [
	"The name of the type, as FEEL writes it."

	self subclassResponsibility
]

{ #category : 'operations' }
FEELType >> negate: aValue [

	^ FEELFailure signal: ('There is no negative of the {1} {2}' format: {
				   self name.
				   (FEELType shortTextOf: aValue) })
]

{ #category : 'private' }
FEELType >> noResultOf: verb with: aValue and: another [

	^ FEELFailure signal: ('I cannot {1} with {2} and {3}' format: {
				   verb.
				   (FEELType shortTextOf: aValue).
				   (FEELType shortTextOf: another) })
]

{ #category : 'analysis' }
FEELType >> placeOf: aValue [
	"An integer that has the same order as the value."

	self subclassResponsibility
]

{ #category : 'analysis' }
FEELType >> placeStep [
	"The distance to a value beside another one that looks natural to a person."

	^ 1
]

{ #category : 'printing' }
FEELType >> print: aValue on: aStream [
	"Write the text that string() answers."

	aValue feelPrintOn: aStream
]

{ #category : 'printing' }
FEELType >> printOn: aStream [

	aStream nextPutAll: self name
]

{ #category : 'accessing' }
FEELType >> property: aName of: aValue ifAbsent: aBlock [
	"Answer what stands behind the point, as in the date.year."

	^ aBlock value
]

{ #category : 'operations' }
FEELType >> raise: aValue to: another [

	^ self noResultOf: 'take the power' with: aValue and: another
]

{ #category : 'converting' }
FEELType >> refuse: aValue [

	^ FEELFailure signal: ('{1} is no {2}' format: {
				   (FEELType shortTextOf: aValue).
				   self name })
]

{ #category : 'accessing' }
FEELType >> resultType [
	"The type of what my values answer when they are called."

	^ FEELType any
]

{ #category : 'printing' }
FEELType >> store: aValue on: aStream [
	"Write the value as it stands inside of a list or a context."

	self print: aValue on: aStream
]

{ #category : 'accessing' }
FEELType >> structure [
	"A type with a name of its own, as a model can define it, answers the type behind the name."

	^ self
]

{ #category : 'operations' }
FEELType >> subtract: left minus: right [

	^ self noResultOf: 'subtract' with: left and: right
]

{ #category : 'analysis' }
FEELType >> valueAfter: aValue [

	^ self valueAt: (self placeOf: aValue) + self placeStep like: aValue
]

{ #category : 'analysis' }
FEELType >> valueAt: anInteger like: aValue [
	"The value with this place, in the zone of the other value. Answer nil when there is none."

	self subclassResponsibility
]

{ #category : 'analysis' }
FEELType >> valueBefore: aValue [

	^ self valueAt: (self placeOf: aValue) - self placeStep like: aValue
]

{ #category : 'analysis' }
FEELType >> valueBetween: aValue and: another [
	"Answer nil when the two are neighbours."

	| first last |
	first := self placeOf: aValue.
	last := self placeOf: another.
	last - first < 2 ifTrue: [ ^ nil ].
	^ self valueAt: first + last // 2 like: aValue
]
