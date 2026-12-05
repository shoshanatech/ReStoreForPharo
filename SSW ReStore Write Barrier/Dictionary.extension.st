Extension { #name : 'Dictionary' }

{ #category : '*SSW ReStore Write Barrier' }
Dictionary >> isDBImmutable: aBoolean proxy: aDBProxy [

	| keysAreMutable valuesAreMutable |
	self isImmutable: aBoolean.
	array
		isImmutable: aBoolean;
		dbImmutabilityHandler: aDBProxy.
	keysAreMutable := aDBProxy _collectionSpec keyClass
		                  isMutableDirectlyPersistedNonBaseClass.
	valuesAreMutable := aDBProxy _collectionSpec targetClass
		                    isMutableDirectlyPersistedNonBaseClass or: [
		                    false "#setAssociation:isDBImmutable: used to check for collection-other-than-string and mark those immutable too. I think that implies an SSWDBStaticMultiValueCacheDictionarySpec? But the values of that must be proxied objects, right? So then yes, we would just need to mark the collection itself immutable. How do we tell from the spec?" ].

	self associationsDo: [ :assoc |
		assoc
			isImmutable: aBoolean;
			dbImmutabilityHandler: aDBProxy.
		"This wasn't covered and is a Bad Idea--mutable keys will break hashing. Maybe not needed?"
		(keysAreMutable and: [ assoc key notNil ]) ifTrue: [
			assoc key
				isImmutable: aBoolean;
				dbImmutabilityHandler: aDBProxy ].
		(valuesAreMutable and: [ assoc value notNil ]) ifTrue: [
			assoc value
				isImmutable: aBoolean;
				dbImmutabilityHandler: aDBProxy ] ]
]
