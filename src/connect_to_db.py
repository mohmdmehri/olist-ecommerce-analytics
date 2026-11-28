import os

from sqlalchemy import create_engine

USERNAME = "postgres"
PASSWORD = os.environ.get("POSTGRES_PASSWORD")
PORT = 5432
HOST = "localhost"
DATABASE = "olist_ecommerce"

# Step 1: Connect to PostgreSQL
connection_string = (
    f"postgresql+psycopg2://{USERNAME}:{PASSWORD}@{HOST}:{PORT}/{DATABASE}"
)
engine = create_engine(connection_string)


def save_df_to_db(dfs):
    # table_name = "olist"
    # Step 2: Load dataFrame into PostgreSQL
    for name, df in dfs.items():
        df.to_sql(name, engine, if_exists="replace", index=False)
        print(
            f"Data Frame \033[101m\033[97m {name} \033[0m loaded in {name} successfully!"
        )


if __name__ == "__main__":
    pass

