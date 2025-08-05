import os
from app import app, db, Site, Media

def seed_data():
    with app.app_context():
        # Clear existing data
        db.drop_all()
        db.create_all()

        # --- Seed Sites ---
        site1 = Site(
            name="Federal Hall",
            latitude=40.7075,
            longitude=-74.0103,
            description="The first capitol of the United States, and the site of George Washington's inauguration.",
            history="Federal Hall, built in 1700 as New York's City Hall, later served as the first capitol of the United States under the Constitution. It was the site of George Washington's inauguration as the first President of the United States in 1789."
        )

        site2 = Site(
            name="Fraunces Tavern",
            latitude=40.7033,
            longitude=-74.0113,
            description="A museum and restaurant that played a role in pre-Revolutionary activities.",
            history="Fraunces Tavern is a landmark museum and restaurant in New York City, situated at 54 Pearl Street at the corner of Broad Street in the Financial District of Lower Manhattan. The location played a prominent role in history before, during, and after the American Revolution, serving as a headquarters for George Washington, a venue for peace negotiations with the British, and housing federal offices in the Early Republic."
        )

        site3 = Site(
            name="African Burial Ground National Monument",
            latitude=40.7145,
            longitude=-74.0045,
            description="A memorial to the estimated 15,000 Africans buried there in the 17th and 18th centuries.",
            history="The African Burial Ground National Monument is a monument at Duane Street and African Burial Ground Way (Elk Street) in the Civic Center section of Lower Manhattan, New York City. The monument is built on a site that was part of the 17th and 18th centuries' burial ground for both free and enslaved Africans."
        )

        db.session.add_all([site1, site2, site3])
        db.session.commit()

        # --- Seed Media ---
        media1 = Media(site_id=site1.id, type='image', url='https://www.nps.gov/feha/planyourvisit/images/Federal-Hall-Steps-and-Statue-for-website.jpg', caption='Federal Hall National Memorial')
        media2 = Media(site_id=site2.id, type='image', url='https://upload.wikimedia.org/wikipedia/commons/thumb/e/e8/Fraunces_Tavern_3.jpg/800px-Fraunces_Tavern_3.jpg', caption='Fraunces Tavern')
        media3 = Media(site_id=site3.id, type='image', url='https://www.nps.gov/common/uploads/grid_builder/afbg/04A8665B-1DD8-B71C-0785D4261314C93C.jpg', caption='African Burial Ground National Monument')
        media4 = Media(site_id=site2.id, type='audio', url='https://example.com/audio/fraunces_tavern.mp3', caption='Audio guide for Fraunces Tavern')


        db.session.add_all([media1, media2, media3, media4])
        db.session.commit()

        print("Database seeded successfully!")

if __name__ == '__main__':
    seed_data() 